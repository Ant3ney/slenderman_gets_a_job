(() => {
    const START_LEAD = 0.025;
    const TRANSPORT_FADE = 0.01;
    const PARAM_FADE = 0.025;
    const MAX_TIMESTAMP_AGE = 0.25;
    const OVERDRIVE_CURVATURE = 90;
    const OVERDRIVE_LEVEL = 0.105;
    const CURVE_RADIUS = 4096;
    const makeup = 1 + OVERDRIVE_LEVEL * OVERDRIVE_CURVATURE;
    const saturation = Float32Array.from({ length: 2 * CURVE_RADIUS + 1 }, (_, i) => {
        const sample = i / CURVE_RADIUS - 1;
        return makeup * sample / (1 + OVERDRIVE_CURVATURE * Math.abs(sample));
    });

    let context;
    let master;
    let tracks = [];
    let duration = 0;
    let trackKey;
    let decodeVersion = 0;
    let decoding = false;
    let failure = "";
    let playback;
    let offset = 0;
    let playbackRate = 1;
    let extraOutputDelay = 0;
    let requested = false;
    let volume = 1;
    let trim = 1;
    let levels = [1, 1];
    let distortion = [0, 0];

    function unlock() {
        if (!context) {
            const AudioContext = globalThis.AudioContext || globalThis.webkitAudioContext;
            if (!AudioContext) {
                failure = "This browser could not open Web Audio.";
                return;
            }
            context = new AudioContext({ latencyHint: "interactive" });
            master = context.createGain();
            master.gain.value = volume * trim;
            master.connect(context.destination);
        }
        if (context.state !== "running") {
            context.resume().then(begin).catch(() => {
                failure = "The browser could not start playback.";
            });
        }
    }

    function outputTime() {
        const now = context.currentTime;
        const baseLatency = Math.max(0, context.baseLatency || 0);
        const outputLatency = Math.max(0, context.outputLatency || 0);
        const fromLatency = now - baseLatency - outputLatency;
        const stamp = context.getOutputTimestamp?.();
        const age = (performance.now() - stamp?.performanceTime) / 1000;
        if (stamp?.performanceTime > 0 && age >= 0 && age <= MAX_TIMESTAMP_AGE &&
            Number.isFinite(stamp.contextTime) && stamp.contextTime >= 0 && stamp.contextTime <= now) {
            // Some browsers report a fresh timestamp ahead of the device latency estimate.
            return Math.min(fromLatency, stamp.contextTime + age) - extraOutputDelay;
        }
        return fromLatency - extraOutputDelay;
    }

    function position() {
        if (!playback) {
            return offset;
        }
        const audible = offset + Math.max(0, outputTime() - playback.startAt) * playbackRate;
        playback.position = Math.max(playback.position, Math.min(duration, audible));
        return playback.position;
    }

    function ramp(param, value, now, seconds) {
        if (param.cancelAndHoldAtTime) {
            param.cancelAndHoldAtTime(now);
        } else {
            const current = param.value;
            param.cancelScheduledValues(now);
            param.setValueAtTime(current, now);
        }
        param.linearRampToValueAtTime(value, now + seconds);
    }

    function silence() {
        if (!playback) {
            return;
        }
        const now = context.currentTime;
        const end = now + TRANSPORT_FADE;
        for (const { source, gate } of playback.voices) {
            if (now < playback.startAt) {
                source.stop(now);
            } else {
                ramp(gate.gain, 0, now, TRANSPORT_FADE);
                source.stop(end);
            }
        }
        playback = null;
    }

    function stop() {
        requested = false;
        silence();
        offset = 0;
    }

    function makeTrack(buffer, index) {
        const level = context.createGain();
        const dry = context.createGain();
        const wet = context.createGain();
        const shaper = context.createWaveShaper();
        shaper.curve = saturation;
        dry.gain.value = 1 - distortion[index];
        wet.gain.value = distortion[index];
        level.gain.value = levels[index];
        dry.connect(level);
        shaper.connect(wet);
        wet.connect(level);
        level.connect(master);
        return { buffer, level, dry, shaper, wet };
    }

    function begin() {
        if (!requested || !tracks.length || playback || context.state !== "running" || offset >= duration) {
            return;
        }
        const voices = tracks.map(({ buffer, dry, shaper }) => {
            const source = context.createBufferSource();
            const gate = context.createGain();
            source.buffer = buffer;
            source.playbackRate.value = playbackRate;
            source.connect(gate);
            gate.connect(dry);
            gate.connect(shaper);
            source.onended = () => {
                source.disconnect();
                gate.disconnect();
            };
            return { source, gate };
        });
        // The same scheduled time and offset keep both sources sample-aligned at any gain.
        const startAt = context.currentTime + START_LEAD;
        for (const { source, gate } of voices) {
            gate.gain.setValueAtTime(0, startAt);
            gate.gain.linearRampToValueAtTime(1, startAt + TRANSPORT_FADE);
            source.start(startAt, offset, duration - offset);
        }
        playback = { startAt, voices, position: offset };
    }

    function decodedBytes(encoded) {
        if (Uint8Array.fromBase64) {
            return Uint8Array.fromBase64(encoded);
        }
        const binary = atob(encoded);
        return Uint8Array.from(binary, (byte) => byte.charCodeAt(0));
    }

    function decode(encoded) {
        return context.decodeAudioData(decodedBytes(encoded).buffer);
    }

    async function prepare(key, primary, instrumental) {
        stop();
        trackKey = key;
        const version = ++decodeVersion;
        for (const track of tracks) {
            track.level.disconnect();
        }
        tracks = [];
        duration = 0;
        failure = "";
        unlock();
        if (!context) {
            return;
        }
        decoding = true;
        try {
            const buffers = await Promise.all(instrumental ? [decode(primary), decode(instrumental)] : [decode(primary)]);
            if (version !== decodeVersion) {
                return;
            }
            duration = Math.min(...buffers.map((buffer) => buffer.duration));
            if (buffers.some((buffer) => buffer.duration - duration > 0.002)) {
                failure = "The recordings have different lengths.";
                return;
            }
            tracks = buffers.map(makeTrack);
            begin();
        } catch {
            if (version === decodeVersion) {
                failure = "This browser could not decode the recording.";
            }
        } finally {
            if (version === decodeVersion) {
                decoding = false;
            }
        }
    }

    function applyVolume() {
        if (master) {
            ramp(master.gain, volume * trim, context.currentTime, PARAM_FADE);
        }
    }

    globalThis.BakerySong = {
        unlock,
        prepare,
        position,
        stop,
        ready: (key) => trackKey === key && (tracks.length > 0 || decoding),
        error: () => failure,
        finished: () => requested && tracks.length > 0 && position() >= duration,
        playFrom(seconds, rate) {
            offset = seconds;
            playbackRate = rate;
            this.play();
        },
        play() {
            requested = true;
            unlock();
            begin();
        },
        pause() {
            requested = false;
            offset = position();
            silence();
        },
        seek(seconds) {
            silence();
            offset = duration > 0 ? Math.min(seconds, duration) : seconds;
            begin();
        },
        setTrim(value) {
            trim = value;
            applyVolume();
        },
        setVolume(value) {
            volume = value;
            applyVolume();
        },
        setOutputDelay(seconds) {
            extraOutputDelay = seconds;
        },
        setMix(vocal, instrumental, vocalFx, instrumentalFx) {
            levels = [vocal, instrumental];
            distortion = [vocalFx, instrumentalFx];
            if (!tracks.length) {
                return;
            }
            const now = context.currentTime;
            tracks.forEach((track, index) => {
                const wet = distortion[index];
                ramp(track.level.gain, levels[index], now, PARAM_FADE);
                ramp(track.dry.gain, 1 - wet, now, PARAM_FADE);
                ramp(track.wet.gain, wet, now, PARAM_FADE);
            });
        },
    };

    const horrorBuffers = [];
    let horrorMaster;
    let beds = [];
    let bedLevels = [0, 0];
    let bedsPaused = false;
    let scare;

    function playEffect(buffer, loop, level, onFinished) {
        const source = context.createBufferSource();
        const gain = context.createGain();
        source.buffer = buffer;
        source.loop = loop;
        gain.gain.value = level;
        source.connect(gain);
        gain.connect(horrorMaster);
        const effect = { source, gain };
        source.onended = () => {
            source.disconnect();
            gain.disconnect();
            if (scare === effect) {
                scare = null;
                onFinished?.();
            }
        };
        source.start();
        return effect;
    }

    function stopEffect(effect) {
        const now = context.currentTime;
        ramp(effect.gain.gain, 0, now, TRANSPORT_FADE);
        effect.source.stop(now + TRANSPORT_FADE);
    }

    function applyBedLevels() {
        beds.forEach(({ gain }, index) => {
            ramp(gain.gain, bedsPaused ? 0 : bedLevels[index], context.currentTime, PARAM_FADE);
        });
    }

    function stopBeds() {
        beds.forEach(stopEffect);
        beds = [];
        bedLevels = [0, 0];
    }

    globalThis.BakeryHorror = {
        ready: (index) => Boolean(horrorBuffers[index]),
        prepare(index, encoded, channelCount, sampleRate) {
            unlock();
            if (!context) {
                return;
            }
            if (!horrorMaster) {
                horrorMaster = context.createGain();
                horrorMaster.connect(context.destination);
            }
            const pcm = new DataView(decodedBytes(encoded).buffer);
            const sampleBytes = Int16Array.BYTES_PER_ELEMENT;
            const buffer = context.createBuffer(channelCount, pcm.byteLength / (sampleBytes * channelCount), sampleRate);
            for (let channel = 0; channel < channelCount; channel++) {
                const samples = buffer.getChannelData(channel);
                for (let frame = 0; frame < samples.length; frame++) {
                    samples[frame] = pcm.getInt16((frame * channelCount + channel) * sampleBytes, true) / 32768;
                }
            }
            horrorBuffers[index] = buffer;
        },
        setVolume(value) {
            if (horrorMaster) {
                ramp(horrorMaster.gain, value, context.currentTime, PARAM_FADE);
            }
        },
        setBeds(staticLevel, ambienceLevel) {
            if (staticLevel <= 0 && ambienceLevel <= 0) {
                stopBeds();
                return;
            }
            bedLevels = [staticLevel, ambienceLevel];
            if (!beds.length) {
                beds = horrorBuffers.slice(0, 2).map((buffer) => playEffect(buffer, true, 0));
            }
            applyBedLevels();
        },
        pauseBeds(value) {
            bedsPaused = value;
            applyBedLevels();
        },
        playScare(onFinished) {
            scare = playEffect(horrorBuffers[2], false, 1, onFinished);
        },
        stop() {
            stopBeds();
            bedsPaused = false;
            if (scare) {
                stopEffect(scare);
                scare = null;
            }
        },
    };
})();

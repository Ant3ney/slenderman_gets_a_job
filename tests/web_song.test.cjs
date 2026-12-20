const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { join } = require('node:path');
const test = require('node:test');
const { runInNewContext } = require('node:vm');

const webSong = readFileSync(join(__dirname, '../scripts/audio/web_song.js'), 'utf8');

async function openSong() {
    const node = () => ({
        connect() {}, disconnect() {}, start() {}, stop() {}, playbackRate: {},
        gain: { setValueAtTime() {}, linearRampToValueAtTime() {}, cancelAndHoldAtTime() {} },
    });
    const context = {
        state: 'running', currentTime: 10, baseLatency: 0.02, outputLatency: 0.98,
        createGain: node, createBufferSource: node, createWaveShaper: node,
        decodeAudioData: async () => ({ duration: 5 }),
    };
    const scope = { AudioContext: function () { return context; }, atob, performance: { now: () => 5000 } };
    runInNewContext(webSong, scope);
    const song = scope.BakerySong;
    await song.prepare('song.mp3', 'AA==');
    song.playFrom(0, 1);
    return { song, context };
}

function timeIs(actual, expected) {
    assert.ok(Math.abs(actual - expected) < 1e-9, `Expected ${expected}s, received ${actual}s`);
}

test('an optimistic timestamp cannot advance the notes past one second of reported device delay', async () => {
    const { song, context } = await openSong();
    context.getOutputTimestamp = () => ({ contextTime: context.currentTime - 0.03, performanceTime: 4980 });
    context.currentTime = 10.6;
    timeIs(song.position(), 0);
    context.currentTime = 12.025;
    timeIs(song.position(), 1);
});

test('a fresh output timestamp can account for delay beyond the reported estimate', async () => {
    const { song, context } = await openSong();
    context.outputLatency = 0.01;
    context.getOutputTimestamp = () => ({ contextTime: 10.775, performanceTime: 4950 });
    context.currentTime = 11.025;
    timeIs(song.position(), 0.8);
    context.getOutputTimestamp = () => ({ contextTime: 10.775, performanceTime: 4000 });
    context.currentTime = 12.025;
    timeIs(song.position(), 1.97);
});

test('manual delay follows the audible clock through pausing, seeking and the end of the song', async () => {
    const { song, context } = await openSong();
    song.setOutputDelay(0.4);
    context.currentTime = 12.425;
    timeIs(song.position(), 1);
    context.outputLatency += 0.1;
    song.pause();
    timeIs(song.position(), 1);
    context.currentTime = 18;
    song.seek(4);
    song.play();
    context.currentTime = 20.375;
    timeIs(song.position(), 4.85);
    assert.equal(song.finished(), false);
    context.currentTime = 20.6;
    assert.equal(song.finished(), true);
});

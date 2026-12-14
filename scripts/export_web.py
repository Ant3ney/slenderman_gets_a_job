import argparse
from html import escape
from pathlib import Path
import struct
import subprocess
from urllib.parse import urljoin, urlsplit


PROJECT = Path(__file__).resolve().parents[1]
PREVIEW = PROJECT / "assets/branding/web/slenderman-gets-a-job-preview.png"
TITLE = "Slenderman Gets a Job"
DESCRIPTION = "A four-lane rhythm game set at Morrow Street Bakery."
IMAGE_ALT = "Slenderman in a flour-dusted apron leans over bread dough beside the game title."


def main():
    parser = argparse.ArgumentParser(description="Export the game with social sharing metadata.")
    parser.add_argument("public_url", help="Public URL where the game will be hosted")
    parser.add_argument("--output-dir", type=Path, default=PROJECT / "builds/web")
    args = parser.parse_args()

    try:
        url = urlsplit(args.public_url)
    except ValueError as error:
        parser.error(str(error))
    if (
        url.scheme not in ("http", "https")
        or not url.hostname
        or url.username is not None
        or url.query
        or url.fragment
    ):
        parser.error("Use an absolute HTTP or HTTPS game URL without credentials, a query, or a fragment.")
    page_url = url.geturl()
    if not url.path.endswith(("/", "/index.html")):
        page_url += "/"

    image = PREVIEW.read_bytes()
    width, height = struct.unpack_from(">II", image, 16)  # PNG IHDR dimensions.
    image_url = urljoin(page_url, PREVIEW.name)
    metadata = (
        ("name", "description", DESCRIPTION),
        ("property", "og:type", "website"),
        ("property", "og:title", TITLE),
        ("property", "og:description", DESCRIPTION),
        ("property", "og:url", page_url),
        ("property", "og:image", image_url),
        ("property", "og:image:type", "image/png"),
        ("property", "og:image:width", str(width)),
        ("property", "og:image:height", str(height)),
        ("property", "og:image:alt", IMAGE_ALT),
        ("name", "twitter:card", "summary_large_image"),
        ("name", "twitter:image", image_url),
        ("name", "twitter:image:alt", IMAGE_ALT),
    )
    tags = "\n".join(
        f'<meta {attribute}="{key}" content="{escape(value)}">'
        for attribute, key, value in metadata
    )

    output = args.output_dir.resolve()
    output.mkdir(parents=True, exist_ok=True)
    index = output / "index.html"
    godot = ["godot", "--headless", "--path", str(PROJECT)]
    subprocess.run([*godot, "--import"], check=True)
    subprocess.run([*godot, "--export-release", "Web", str(index)], check=True)

    html = index.read_text(encoding="utf-8")
    if "</head>" not in html:
        parser.exit(1, "The exported index.html has no closing head tag.\n")
    (output / PREVIEW.name).write_bytes(image)
    index.write_text(html.replace("</head>", f"{tags}\n</head>", 1), encoding="utf-8")
    print(f"Web build with social sharing metadata exported to {output}")


if __name__ == "__main__":
    main()

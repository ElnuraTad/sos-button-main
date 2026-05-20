"""Generate the app icon (1024x1024 PNG) + adaptive-icon foreground."""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
ASSETS.mkdir(exist_ok=True)

DANGER = (229, 57, 53)        # AppColors.danger
DANGER_DARK = (183, 28, 28)   # AppColors.dangerDark
WHITE = (255, 255, 255)
BG_DARK = (15, 15, 18)


def radial_gradient(size, inner, outer):
    img = Image.new("RGB", (size, size), outer)
    cx = cy = size / 2
    max_r = (cx ** 2 + cy ** 2) ** 0.5
    pixels = img.load()
    for y in range(size):
        for x in range(size):
            r = ((x - cx) ** 2 + (y - cy) ** 2) ** 0.5
            t = min(r / max_r, 1)
            pixels[x, y] = tuple(
                int(inner[i] * (1 - t) + outer[i] * t) for i in range(3)
            )
    return img


def make_icon(out_path: Path, size=1024, with_bg=True, padding=0):
    if with_bg:
        bg = radial_gradient(size, DANGER, DANGER_DARK)
        # Round mask for the background.
        mask = Image.new("L", (size, size), 0)
        d = ImageDraw.Draw(mask)
        d.rounded_rectangle(
            (0, 0, size, size), radius=size // 6, fill=255
        )
        rgba = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        rgba.paste(bg, mask=mask)
    else:
        rgba = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        # Round red blob for adaptive foreground.
        circle_mask = Image.new("L", (size, size), 0)
        ImageDraw.Draw(circle_mask).ellipse(
            (size * 0.05, size * 0.05, size * 0.95, size * 0.95), fill=255
        )
        bg = radial_gradient(size, DANGER, DANGER_DARK)
        rgba.paste(bg, mask=circle_mask)

    # Draw "SOS" centered.
    d = ImageDraw.Draw(rgba)
    text = "SOS"
    # Try to load a system bold font; fall back to default.
    font = None
    candidates = [
        r"C:\Windows\Fonts\arialbd.ttf",
        r"C:\Windows\Fonts\arial.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    ]
    target_height = int(size * 0.42)
    for c in candidates:
        try:
            font = ImageFont.truetype(c, target_height)
            break
        except (OSError, IOError):
            continue
    if font is None:
        font = ImageFont.load_default()
    bbox = d.textbbox((0, 0), text, font=font)
    tw = bbox[2] - bbox[0]
    th = bbox[3] - bbox[1]
    x = (size - tw) / 2 - bbox[0]
    y = (size - th) / 2 - bbox[1] - size * 0.02

    # Soft shadow
    shadow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.text((x, y + size * 0.01), text, font=font, fill=(0, 0, 0, 90))
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=size * 0.012))
    rgba = Image.alpha_composite(rgba, shadow)

    d = ImageDraw.Draw(rgba)
    d.text((x, y), text, font=font, fill=WHITE + (255,))

    rgba.save(out_path, "PNG")


if __name__ == "__main__":
    icon = ASSETS / "app_icon.png"
    foreground = ASSETS / "app_icon_foreground.png"
    make_icon(icon, size=1024, with_bg=True)
    make_icon(foreground, size=1024, with_bg=False)
    print(f"wrote {icon} and {foreground}")

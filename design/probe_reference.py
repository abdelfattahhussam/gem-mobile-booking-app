from PIL import Image

def probe(path, name):
    im = Image.open(path).convert('RGB')
    w, h = im.size
    px = im.load()
    print(f"=== {name} {w}x{h} ===")

    # Scan a vertical line through field center x=180, print color runs
    x = 180
    runs = []
    prev = None
    start = 0
    for y in range(h):
        c = px[x,y]
        if c != prev:
            if prev is not None:
                runs.append((start, y-1, prev))
            prev = c
            start = y
    runs.append((start, h-1, prev))
    # only show runs longer than 2px
    for (y0,y1,c) in runs:
        if y1-y0 >= 2:
            print(f"  x={x} y {y0}..{y1} (h={y1-y0+1}) color={c}")

probe('design/reference/sign_in.png', 'SIGN IN')
print()
probe('design/reference/sign_up.png', 'SIGN UP')

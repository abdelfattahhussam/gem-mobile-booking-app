from PIL import Image

BG = (255, 253, 249)

def near(c1, c2, tol=3):
    return all(abs(a-b) <= tol for a,b in zip(c1,c2))

def probe_column(path, name, x):
    im = Image.open(path).convert('RGB')
    w, h = im.size
    px = im.load()
    print(f"=== {name} col x={x} ===")
    # find non-background runs
    runs = []
    inrun = False
    start = 0
    for y in range(h):
        c = px[x,y]
        isbg = near(c, BG, 6)
        if not isbg and not inrun:
            inrun = True
            start = y
        elif isbg and inrun:
            inrun = False
            runs.append((start, y-1))
    if inrun:
        runs.append((start, h-1))
    for (y0,y1) in runs:
        colors = set()
        for y in range(y0, y1+1):
            colors.add(px[x,y])
        main = max(colors, key=lambda c: sum(1 for y in range(y0,y1+1) if px[x,y]==c))
        print(f"  y {y0}..{y1} (h={y1-y0+1}) main={main} ncolors={len(colors)}")

def probe_row(path, name, y):
    im = Image.open(path).convert('RGB')
    w, h = im.size
    px = im.load()
    print(f"=== {name} row y={y} ===")
    runs = []
    inrun = False
    start = 0
    for x in range(w):
        c = px[x,y]
        isbg = near(c, BG, 6)
        if not isbg and not inrun:
            inrun = True
            start = x
        elif isbg and inrun:
            inrun = False
            runs.append((start, x-1))
    if inrun:
        runs.append((start, w-1))
    for (x0,x1) in runs:
        mid = (x0+x1)//2
        print(f"  x {x0}..{x1} (w={x1-x0+1}) color@mid={px[mid,y]}")

def sample(path, name, points):
    im = Image.open(path).convert('RGB')
    px = im.load()
    print(f"=== {name} samples ===")
    for (label, x, y) in points:
        print(f"  {label} ({x},{y}) = {px[x,y]}")

# SIGN IN: column through field left area (x=40, inside field but left of text), center x=180, right x=330
probe_column('design/reference/sign_in.png', 'SIGNIN', 40)
print()
probe_column('design/reference/sign_in.png', 'SIGNIN', 330)
print()
# rows through fields
probe_row('design/reference/sign_in.png', 'SIGNIN', 253)  # phone field mid
print()
probe_row('design/reference/sign_in.png', 'SIGNIN', 339)  # password field mid
print()
# empty region check: rows between button and footer
for y in [470, 500, 530, 560, 590, 620, 650]:
    probe_row('design/reference/sign_in.png', f'SIGNIN y={y}', y)
print()

# color samples
sample('design/reference/sign_in.png', 'SIGNIN', [
    ('title solid', 20, 98),
    ('label Phone', 20, 217),
    ('placeholder', 60, 254),
    ('EG text', 35, 254),
    ('dots', 40, 342),
    ('footer gray', 120, 673),
    ('signup link', 250, 673),
    ('button text', 180, 430),
])

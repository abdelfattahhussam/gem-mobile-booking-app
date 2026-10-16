from PIL import Image

def analyze(path, name):
    im = Image.open(path).convert('RGB')
    w, h = im.size
    print(f"=== {name} {w}x{h} ===")
    px = im.load()

    print("bg samples:", px[5,400], px[w-5,400], px[w//2,200])

    # Find orange button rows (approx #EE7103)
    orange_rows = []
    for y in range(h):
        cnt = 0
        for x in range(0, w, 4):
            r,g,b = px[x,y]
            if r>220 and 90<g<160 and b<60:
                cnt += 1
        if cnt > 50:
            orange_rows.append(y)
    if orange_rows:
        print(f"orange button rows: {orange_rows[0]}..{orange_rows[-1]} (height {orange_rows[-1]-orange_rows[0]+1})")
        ym = (orange_rows[0]+orange_rows[-1])//2
        xs = [x for x in range(w) if (lambda c: c[0]>220 and 90<c[1]<160 and c[2]<60)(px[x,ym])]
        print(f"orange button x: {xs[0]}..{xs[-1]} (width {xs[-1]-xs[0]+1})")
        # sample button color
        print("button color:", px[xs[len(xs)//2], ym])

    # Find input field rows: light gray fill ~#F7F6F6 distinct from bg
    field_rows = []
    for y in range(h):
        cnt = 0
        for x in range(20, w-20, 4):
            r,g,b = px[x,y]
            if 240<=r<=250 and 240<=g<=250 and 240<=b<=250 and abs(r-b)<=4:
                cnt += 1
        if cnt > 60:
            field_rows.append(y)
    groups = []
    if field_rows:
        start = prev = field_rows[0]
        for y in field_rows[1:]:
            if y - prev > 3:
                groups.append((start, prev))
                start = y
            prev = y
        groups.append((start, prev))
    print(f"field-ish row groups: {groups}")
    for (y0,y1) in groups:
        ym = (y0+y1)//2
        xs = [x for x in range(w) if (lambda c: 240<=c[0]<=250 and 240<=c[1]<=250 and 240<=c[2]<=250 and abs(c[0]-c[2])<=4)(px[x,ym])]
        if xs:
            print(f"  field y {y0}..{y1} (h={y1-y0+1}) x {xs[0]}..{xs[-1]} (w={xs[-1]-xs[0]+1})")
            print(f"  field color: {px[(xs[0]+xs[-1])//2, ym]}")

    # Dark text rows
    text_rows = []
    for y in range(h):
        cnt = 0
        for x in range(0, w, 3):
            r,g,b = px[x,y]
            if r<120 and g<120 and b<120:
                cnt += 1
        if cnt > 3:
            text_rows.append(y)
    groups = []
    if text_rows:
        start = prev = text_rows[0]
        for y in text_rows[1:]:
            if y - prev > 4:
                groups.append((start, prev))
                start = y
            prev = y
        groups.append((start, prev))
    print(f"dark text row groups: {groups}")
    for (y0,y1) in groups:
        xs = []
        for y in range(y0, y1+1):
            for x in range(w):
                r,g,b = px[x,y]
                if r<120 and g<120 and b<120:
                    xs.append(x)
        if xs:
            print(f"  text y {y0}..{y1} (h={y1-y0+1}) x {min(xs)}..{max(xs)}")

    # Brownish title text
    brown_rows = []
    for y in range(h):
        cnt = 0
        for x in range(0, w, 3):
            r,g,b = px[x,y]
            if 90<r<160 and 75<g<140 and 55<b<120 and r>g>b:
                cnt += 1
        if cnt > 3:
            brown_rows.append(y)
    groups = []
    if brown_rows:
        start = prev = brown_rows[0]
        for y in brown_rows[1:]:
            if y - prev > 4:
                groups.append((start, prev))
                start = y
            prev = y
        groups.append((start, prev))
    print(f"brown title row groups: {groups}")
    for (y0,y1) in groups:
        xs = []
        for y in range(y0, y1+1):
            for x in range(w):
                r,g,b = px[x,y]
                if 90<r<160 and 75<g<140 and 55<b<120 and r>g>b:
                    xs.append(x)
        if xs:
            print(f"  title y {y0}..{y1} (h={y1-y0+1}) x {min(xs)}..{max(xs)}")

analyze('design/reference/sign_in.png', 'SIGN IN')
print()
analyze('design/reference/sign_up.png', 'SIGN UP')

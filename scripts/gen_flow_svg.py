# 運用フロー図（docs/images/flow-light.svg・flow-dark.svg）を生成する。
# 使い方: python3 scripts/gen_flow_svg.py docs/images
import sys
out_dir = sys.argv[1]
C = [110, 263, 416, 569]
W, H = 138, 52
ROWS = [  # (lane, title, subtitle, kind, strong)
 (0,"① 指示","何を作りたいか","human",False),
 (1,"② 仕様PR","spec・design・契約","cmd",False),
 (2,"③ G1 レビュー","/review-spec","code",False),
 (0,"④ G1 承認","マージで凍結","human",True),
 (1,"⑤ Issue化","ready を付ける","cmd",False),
 (2,"⑥ 実装・テスト","→ PR（review）","code",False),
 (3,"⑦ CI","PRごとに自動テスト","auto",False),
 (1,"⑧ G2 レビュー","対応表・2往復まで","cmd",False),
 (0,"⑨ G2 マージ","＝デプロイの承認","human",True),
 (3,"⑩ Deploy","OIDCで鍵なし→AWS","auto",False),
 (1,"⑪ 受け入れ確認","done・status更新","cmd",False),
 (1,"⑫ G3 節目","整合性・変更要求","cmd",True),
]
THEMES = {
 "light": dict(bg="#FFFFFF", head="#2C2C2A", line="#888780", sep="#D3D1C7", note="#5F5E5A",
   cmd=("#EEEDFE","#534AB7","#3C3489","#534AB7"), code=("#E1F5EE","#0F6E56","#085041","#0F6E56"),
   human=("#F1EFE8","#5F5E5A","#444441","#5F5E5A"), auto=("#FFFFFF","#B4B2A9","#2C2C2A","#5F5E5A")),
 "dark": dict(bg="#0D1117", head="#F1EFE8", line="#888780", sep="#444441", note="#B4B2A9",
   cmd=("#3C3489","#AFA9EC","#EEEDFE","#CECBF6"), code=("#085041","#5DCAA5","#E1F5EE","#9FE1CB"),
   human=("#444441","#B4B2A9","#F1EFE8","#D3D1C7"), auto=("#161B22","#5F5E5A","#F1EFE8","#B4B2A9")),
}
FONT = "-apple-system, BlinkMacSystemFont, 'Hiragino Sans', 'Hiragino Kaku Gothic ProN', 'Noto Sans JP', 'Yu Gothic', Meiryo, sans-serif"
def y(i): return 70 + i*68
def svg(t):
    T = THEMES[t]; o=[]
    o.append(f'<svg xmlns="http://www.w3.org/2000/svg" width="680" height="920" viewBox="0 0 680 920" role="img" aria-labelledby="t d" font-family="{FONT}">')
    o.append('<title id="t">GitHubでの運用フロー</title><desc id="d">本人・司令塔・Claude Code・GitHub Actionsの4レーンで、指示からG3節目までの12ステップを示す</desc>')
    o.append(f'<defs><marker id="a" viewBox="0 0 10 10" refX="8" refY="5" markerWidth="6" markerHeight="6" orient="auto-start-reverse"><path d="M2 1L8 5L2 9" fill="none" stroke="{T["line"]}" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/></marker></defs>')
    o.append(f'<rect width="680" height="920" fill="{T["bg"]}"/>')
    for x in (186.5, 339.5, 492.5):
        o.append(f'<line x1="{x}" y1="28" x2="{x}" y2="875" stroke="{T["sep"]}" stroke-width="1" stroke-dasharray="3 4"/>')
    for c,name in zip(C,["本人","司令塔","Claude Code","GitHub Actions"]):
        o.append(f'<text x="{c}" y="45" text-anchor="middle" dominant-baseline="central" font-size="14" font-weight="600" fill="{T["head"]}">{name}</text>')
    for i in range(len(ROWS)-1):
        a,b = C[ROWS[i][0]], C[ROWS[i+1][0]]; y0=y(i)+H; y1=y(i+1)
        dash = ' stroke-dasharray="4 3"' if i==len(ROWS)-2 else ''
        d = f'M{a} {y0} L{b} {y1-2}' if a==b else f'M{a} {y0} L{a} {y0+8} L{b} {y0+8} L{b} {y1-2}'
        o.append(f'<path d="{d}" fill="none" stroke="{T["line"]}" stroke-width="1.2"{dash} marker-end="url(#a)"/>')
    for i,(lane,ti,sub,kind,strong) in enumerate(ROWS):
        fill,stroke,tc,sc = T[kind]; c=C[lane]; yy=y(i)
        o.append(f'<rect x="{c-W//2}" y="{yy}" width="{W}" height="{H}" rx="8" fill="{fill}" stroke="{stroke}" stroke-width="{2 if strong else 0.8}"/>')
        o.append(f'<text x="{c}" y="{yy+18}" text-anchor="middle" dominant-baseline="central" font-size="14" font-weight="600" fill="{tc}">{ti}</text>')
        o.append(f'<text x="{c}" y="{yy+36}" text-anchor="middle" dominant-baseline="central" font-size="12" fill="{sc}">{sub}</text>')
    o.append(f'<text x="416" y="{y(10)+26}" text-anchor="middle" dominant-baseline="central" font-size="12" fill="{T["note"]}">↻ 次のIssueは⑤へ</text>')
    o.append(f'<text x="340" y="900" text-anchor="middle" dominant-baseline="central" font-size="12" fill="{T["note"]}">紫＝司令塔　緑＝Claude Code　灰＝本人　白＝自動　太枠＝本人が判断する場面</text>')
    o.append('</svg>')
    return "\n".join(o)
for t in THEMES:
    open(f"{out_dir}/flow-{t}.svg","w").write(svg(t))
print("ok")

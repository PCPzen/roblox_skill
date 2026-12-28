# Roblox Studio & Blender Custom Skills + MCP Tuning

ชุด **Custom Skills** และ **MCP Tuning Rules** สำหรับใช้งานร่วมกันระหว่าง **Antigravity**, **Blender MCP**, และ **Roblox Studio Official MCP**

## โครงสร้างไฟล์ใน Repository

```text
.agents/
├── rules/
│   └── roblox-mcp-tuning.md                  # กฎจูนการเชื่อมต่อ Roblox Studio MCP (Pre-flight, Safe Edit, Self-Verify)
└── skills/
    ├── roblox-lowpoly-blender/               # ปั้น/ดัดแปลง Low-Poly สไตล์ Quaternius CC0 สำหรับ Roblox
    │   ├── SKILL.md
    │   └── references/quaternius-roblox-specs.md
    ├── roblox-map-and-vfx/                   # สร้างแมพด้วย Luau + Hybrid VFX 5 เลเยอร์ + Sanitize ของจาก Store
    │   ├── SKILL.md
    │   └── references/hybrid-vfx-recipes.md
    └── roblox-pro-animation/                 # ทำแอนิเมชัน R15/R6 ลื่นไหล + รองรับ Eclipse Animator (AnimSaves)
        ├── SKILL.md
        └── references/keyframe-builder-template.md
```

## วิธีนำไปใช้งานกับโปรเจกต์ใหม่

1. คัดลอกโฟลเดอร์ `.agents/` ไปวางที่ Root ของโปรเจกต์ของคุณ — Antigravity จะตรวจเจอทั้ง Rules และ Skills ทั้งหมดให้อัตโนมัติ
2. (ตัวเลือก) หากต้องการซิงค์ Skills เข้าแท็บ **Assistant Settings → Skills → Personal** ของ Roblox Studio ด้วย ให้เปิด Roblox Studio (Official MCP) แล้วสั่งให้ AI เรียก `create_skill` จากไฟล์ `SKILL.md` ได้เลย

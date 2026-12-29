# Roblox Studio & Blender Production Skills + MCP Tuning

ชุด **Custom Skills (7 ตัว)** และ **MCP Tuning Rules (2 ตัว)** ระดับ Production สำหรับใช้งานร่วมกันระหว่าง **Antigravity**, **Blender MCP (`blender`)**, **Roblox Studio Official MCP (`Roblox_Studio`)**, และ **Roblox Studio QA/Profiling MCP (`roblox-studio`)**

## โครงสร้างไฟล์ใน Repository

```text
.agents/
├── rules/
│   ├── roblox-mcp-tuning.md                  # กฎจูน Roblox Studio MCP (Routing Matrix, Pre-flight, ChangeHistory Undo, Chunked Yield, Sanitizer)
│   └── blender-mcp-tuning.md                 # กฎจูน Blender MCP (Tool-first, Mode/Active hygiene, Blender 4.1+ safe, Visual Verify)
└── skills/
    ├── roblox-lowpoly-blender/               # ปั้น/ดัดแปลง Low-Poly สไตล์ Quaternius CC0 + Blender 4.1+ & Pre-Export Validator
    │   ├── SKILL.md
    │   └── references/quaternius-roblox-specs.md
    ├── roblox-map-and-vfx/                   # สร้างแมพ Undo-safe + Hybrid VFX 5 เลเยอร์ (Client-side) + Sanitizer + Lighting Presets
    │   ├── SKILL.md
    │   └── references/hybrid-vfx-recipes.md
    ├── roblox-pro-animation/                 # แอนิเมชัน R15/R6 ลื่นไหล + KeyframeMarker + Eclipse Animator (AnimSaves) + Video Review
    │   ├── SKILL.md
    │   └── references/keyframe-builder-template.md
    ├── roblox-combat-and-hitboxes/           # ระบบต่อสู้ Spatial Query Hitbox + Server Authority + LinearVelocity Knockback + Hitstop
    │   ├── SKILL.md
    │   └── references/combat-system-template.md
    ├── roblox-architecture-and-netcode/      # โครงสร้าง --!strict Luau + Anti-Exploit Validation + Remote Selection + Cleanup/Trove
    │   ├── SKILL.md
    │   └── references/architecture-patterns.md
    ├── roblox-ui-and-hud/                    # Responsive UI (Scale + AspectRatio + CanvasGroup) + Multi-Device Matrix QA
    │   ├── SKILL.md
    │   └── references/responsive-ui-recipes.md
    └── roblox-qa-and-profiling/              # Automated Solo/Multiplayer Playtest + Network Stress + Memory & Script Profiling
        ├── SKILL.md
        └── references/qa-profiling-checklist.md
```

## วิธีนำไปใช้งาน

### 1. ใช้งานกับ Antigravity (Project-level)
คัดลอกโฟลเดอร์ `.agents/` ไปวางที่ Root ของโปรเจกต์เกมของคุณ — Antigravity จะโหลด Rules ทั้ง 2 ไฟล์และ Skills ทั้ง 7 ตัวให้อัตโนมัติ

### 2. ซิงค์ Skills เข้า Roblox Studio Assistant (Personal Skills)
เมื่อเปิด Roblox Studio ที่เชื่อมต่อ Official MCP (`Roblox_Studio`) อยู่ เครื่องมือ `list_roblox_skills`, `create_skill`, และ `edit_skill` จะเปิดใช้งานอัตโนมัติ:
1. สามารถสั่งให้ AI ซิงค์หรืออัปเดต Skills จากโฟลเดอร์ `.agents/` เข้า **Assistant Settings → Skills → Personal** ได้โดยตรงผ่าน `create_skill` / `edit_skill`
2. ตรวจสอบรายการที่ซิงค์แล้วได้ใน Roblox Studio ที่เมนู `…` มุมขวาบนของแผง **Assistant** → **Assistant Settings → Skills → Personal**

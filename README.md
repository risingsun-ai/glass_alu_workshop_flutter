# Glass & Aluminum Workshop CAD/MES Flutter Frontend

A hardware-accelerated **Flutter** frontend for the `glass_alu_optimizer` Rust/Axum engine, featuring:
- **Interactive CAD `CustomPaint` Viewport (`CadCutMapCanvas`):** Google Maps-style focal-point zoom (pinch, mouse-wheel, double-tap, `+`/`-`/`Fit`), pan, live cursor millimeter coordinates, and dynamic metric scale bar.
- **Stage-by-Stage CNC Playback:** Plays back cuts in strict execution order (`Stage 1 Rip -> Stage 2 Crosscut -> Stage 3 Subcut -> Stage 4 Trim`) with animated scoring wheel head and interactive `guillotine_tree_json` highlighting.
- **Cutting Job & Material Specification:** Dynamic material selection, kerf & $b_{\min}$ tuning, rectangular cut-list builder, live quote (`50ms`) vs. batch (`1000ms`) optimization, floor release, and safe job rollback.
- **Closed-Loop Remnant Inventory & Materials CRUD:** Live remnant QR cards, stock sync, and full CRUD management for materials and stock sheets.

## Quick Start

```bash
flutter pub get
flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8080
```

---

```
{
  {
  "job_id": "836292fe-e0c1-40bf-b33f-912ed88557e3",
  "job_number": "JOB-2026-2291",
  "customer_name": "Skyline Facade Ltd.",
  "material_id": "33333333-3333-3333-3333-333333333333",
  "status": "RELEASED",
  "total_sheet_cost": 69.67,
  "total_reusable_area_m2": 0.414,
  "overall_utilization_pct": 0,
  "released_at": "2026-11-23T17:29:44.174757Z",
  "completed_at": null,
  "created_at": "2026-11-23T14:59:25.171176Z"
}
  "layouts": [
    {
      "sequence_num": 1,
      "stock_item_id": "bd2ad7e9-9c70-4ea4-9740-506f3e3ffd15",
      "sheet_sku": "ACP-4MM-3050x1500",
      "is_remnant": false,
      "raw_width_mm": 3050,
      "raw_height_mm": 1500,
      "raw_width_units": 305000,
      "raw_height_units": 150000,
      "utilization_pct": 71.18688524590165,
      "sheet_cost": 95,
      "placed_parts": [
        {
          "part_id": "TRANSOM-B#5",
          "x": 1000,
          "y": 1000,
          "width": 46000,
          "height": 118000,
          "rotated": true,
          "stage1_strip_idx": 0,
          "stage2_block_idx": 0
        },
        {
          "part_id": "TRANSOM-B#4",
          "x": 47350,
          "y": 1000,
          "width": 118000,
          "height": 46000,
          "rotated": false,
          "stage1_strip_idx": 1,
          "stage2_block_idx": 0
        },
        {
          "part_id": "TRANSOM-B#3",
          "x": 47350,
          "y": 47350,
          "width": 118000,
          "height": 46000,
          "rotated": false,
          "stage1_strip_idx": 1,
          "stage2_block_idx": 1
        },
        {
          "part_id": "TRANSOM-B#6",
          "x": 47350,
          "y": 93700,
          "width": 118000,
          "height": 46000,
          "rotated": false,
          "stage1_strip_idx": 1,
          "stage2_block_idx": 2
        },
        {
          "part_id": "TRANSOM-B#1",
          "x": 165700,
          "y": 1000,
          "width": 46000,
          "height": 118000,
          "rotated": true,
          "stage1_strip_idx": 2,
          "stage2_block_idx": 0
        },
        {
          "part_id": "TRANSOM-B#2",
          "x": 212050,
          "y": 1000,
          "width": 46000,
          "height": 118000,
          "rotated": true,
          "stage1_strip_idx": 3,
          "stage2_block_idx": 0
        }
      ],
      "cut_lines": [
        {
          "stage": "Stage2HorizontalCrosscut",
          "x1": 1000,
          "y1": 119175,
          "x2": 47000,
          "y2": 119175
        },
        {
          "stage": "Stage1VerticalRip",
          "x1": 47175,
          "y1": 1000,
          "x2": 47175,
          "y2": 149000
        },
        {
          "stage": "Stage2HorizontalCrosscut",
          "x1": 47350,
          "y1": 47175,
          "x2": 165350,
          "y2": 47175
        },
        {
          "stage": "Stage2HorizontalCrosscut",
          "x1": 47350,
          "y1": 93525,
          "x2": 165350,
          "y2": 93525
        },
        {
          "stage": "Stage2HorizontalCrosscut",
          "x1": 47350,
          "y1": 139875,
          "x2": 165350,
          "y2": 139875
        },
        {
          "stage": "Stage1VerticalRip",
          "x1": 165525,
          "y1": 1000,
          "x2": 165525,
          "y2": 149000
        },
        {
          "stage": "Stage2HorizontalCrosscut",
          "x1": 165700,
          "y1": 119175,
          "x2": 211700,
          "y2": 119175
        },
        {
          "stage": "Stage1VerticalRip",
          "x1": 211875,
          "y1": 1000,
          "x2": 211875,
          "y2": 149000
        },
        {
          "stage": "Stage2HorizontalCrosscut",
          "x1": 212050,
          "y1": 119175,
          "x2": 258050,
          "y2": 119175
        },
        {
          "stage": "Stage1VerticalRip",
          "x1": 258225,
          "y1": 1000,
          "x2": 258225,
          "y2": 149000
        }
      ],
      "reusable_offcuts": [
        {
          "width": 46000,
          "height": 30000,
          "x": 1000,
          "y": 119350
        },
        {
          "width": 46000,
          "height": 30000,
          "x": 165700,
          "y": 119350
        },
        {
          "width": 46000,
          "height": 30000,
          "x": 212050,
          "y": 119350
        },
        {
          "width": 45950,
          "height": 148000,
          "x": 258400,
          "y": 1000
        }
      ],
      "guillotine_tree_json": {
        "axis": "X",
        "stage": 1,
        "strips": [
          {
            "blocks": [
              {
                "block_index": 0,
                "items": [
                  {
                    "height": 118000,
                    "part_id": "TRANSOM-B#5",
                    "rotated": true,
                    "width": 46000,
                    "x": 1000,
                    "y": 1000
                  }
                ]
              }
            ],
            "strip_index": 0
          },
          {
            "blocks": [
              {
                "block_index": 0,
                "items": [
                  {
                    "height": 46000,
                    "part_id": "TRANSOM-B#4",
                    "rotated": false,
                    "width": 118000,
                    "x": 47350,
                    "y": 1000
                  }
                ]
              },
              {
                "block_index": 1,
                "items": [
                  {
                    "height": 46000,
                    "part_id": "TRANSOM-B#3",
                    "rotated": false,
                    "width": 118000,
                    "x": 47350,
                    "y": 47350
                  }
                ]
              },
              {
                "block_index": 2,
                "items": [
                  {
                    "height": 46000,
                    "part_id": "TRANSOM-B#6",
                    "rotated": false,
                    "width": 118000,
                    "x": 47350,
                    "y": 93700
                  }
                ]
              }
            ],
            "strip_index": 1
          },
          {
            "blocks": [
              {
                "block_index": 0,
                "items": [
                  {
                    "height": 118000,
                    "part_id": "TRANSOM-B#1",
                    "rotated": true,
                    "width": 46000,
                    "x": 165700,
                    "y": 1000
                  }
                ]
              }
            ],
            "strip_index": 2
          },
          {
            "blocks": [
              {
                "block_index": 0,
                "items": [
                  {
                    "height": 118000,
                    "part_id": "TRANSOM-B#2",
                    "rotated": true,
                    "width": 46000,
                    "x": 212050,
                    "y": 1000
                  }
                ]
              }
            ],
            "strip_index": 3
          }
        ]
      },
      "cnc_gcode": "%\nO1001 (ACP-4MM-3050x1500)\n(SHEET SIZE: 3050.00 X 1500.00 MM | YIELD: 71.19% | PARTS: 6)\n(WHEEL PRESSURE: 2.40 BAR | SCORE FEED: 48000 MM/MIN)\nG21 (METRIC MM)\nG90 (ABSOLUTE POSITIONING)\nG17 (XY PLANE)\nM15 (ENSURE SCORING HEAD UP)\nM21 (VACUUM HOLD-DOWN ACTIVE)\n#100 = 2.40 (CONTROLLER WHEEL PRESSURE BAR)\nG00 X0.000 Y0.000 F90000\n(--- STAGE 1 - FULL VERTICAL RIPS (X) ---)\n(CUT #01)\nG00 X471.750 Y10.000\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X471.750 Y1490.000 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(CUT #02)\nG00 X1655.250 Y1490.000\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X1655.250 Y10.000 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(CUT #03)\nG00 X2118.750 Y10.000\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X2118.750 Y1490.000 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(CUT #04)\nG00 X2582.250 Y1490.000\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X2582.250 Y10.000 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(--- STAGE 2 - HORIZONTAL CROSSCUTS (Y) ---)\n(CUT #05)\nG00 X470.000 Y1191.750\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X10.000 Y1191.750 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(CUT #06)\nG00 X473.500 Y471.750\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X1653.500 Y471.750 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(CUT #07)\nG00 X1653.500 Y935.250\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X473.500 Y935.250 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(CUT #08)\nG00 X473.500 Y1398.750\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X1653.500 Y1398.750 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(CUT #09)\nG00 X1657.000 Y1191.750\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X2117.000 Y1191.750 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(CUT #10)\nG00 X2120.500 Y1191.750\nM14 (SCORING WHEEL DOWN + OIL ON)\nG04 P0.040\nG01 X2580.500 Y1191.750 F48000\nM15 (SCORING WHEEL UP + OIL OFF)\n(--- END OF SHEET PROGRAM ---)\nG00 X0.000 Y1500.000 (PARK BRIDGE AT REAR HOME)\nM20 (AIR FLOTATION ON FOR BREAKOUT)\nM30 (PROGRAM END & REWIND)\n%\n",
      "svg_diagram": "<svg xmlns=\"http://www.w3.org/2000/svg\" viewBox=\"0 0 3330.00 1840.00\" width=\"100%\" height=\"100%\" font-family=\"system-ui, -apple-system, Segoe UI, Roboto, monospace\">\n<defs>\n  <pattern id=\"wasteHatch\" width=\"24\" height=\"24\" patternTransform=\"rotate(45 0 0)\" patternUnits=\"userSpaceOnUse\">\n    <line x1=\"0\" y1=\"0\" x2=\"0\" y2=\"24\" stroke=\"#cbd5e1\" stroke-width=\"2\" />\n  </pattern>\n  <style>\n    .part-group { cursor: pointer; transition: opacity 0.15s ease; }\n    .part-group:hover .part-rect { fill: #bae6fd; stroke: #0284c7; stroke-width: 4; }\n    .offcut-group { cursor: pointer; }\n    .offcut-group:hover .offcut-rect { fill: #bbf7d0; stroke-width: 4; }\n    .cut-line { stroke-linecap: butt; transition: stroke-width 0.15s ease; }\n    .cut-line:hover { stroke-width: 7 !important; }\n  </style>\n</defs>\n<rect x=\"0\" y=\"0\" width=\"3330.00\" height=\"1840.00\" fill=\"#f8fafc\" />\n<text x=\"140.00\" y=\"77.00\" font-size=\"38\" font-weight=\"700\" fill=\"#0f172a\">SHEET: ACP-4MM-3050x1500 (3050 × 1500 mm) — Yield: 71.19% | Cuts: 10 | Offcuts: 4</text>\n<g transform=\"translate(140.00, 180.00)\">\n  <rect x=\"0\" y=\"0\" width=\"3050.00\" height=\"1500.00\" fill=\"url(#wasteHatch)\" stroke=\"#334155\" stroke-width=\"4\" />\n  <text x=\"1525.00\" y=\"1548.00\" text-anchor=\"middle\" font-size=\"32\" font-weight=\"600\" fill=\"#334155\">3050.0 mm</text>\n  <text x=\"-38\" y=\"750.00\" text-anchor=\"middle\" font-size=\"32\" font-weight=\"600\" fill=\"#334155\" transform=\"rotate(-90, -38, 750.00)\">1500.0 mm</text>\n  <g class=\"offcut-group\" data-offcut-idx=\"1\">\n    <title>REUSABLE OFFCUT #1 | 460.0 x 300.0 mm at (10.0, 1193.5)</title>\n    <rect class=\"offcut-rect\" x=\"10.00\" y=\"6.50\" width=\"460.00\" height=\"300.00\" fill=\"#dcfce7\" stroke=\"#16a34a\" stroke-width=\"3\" stroke-dasharray=\"14,8\" />\n    <text x=\"240.00\" y=\"156.50\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#15803d\">OFFCUT 460×300</text>\n  </g>\n  <g class=\"offcut-group\" data-offcut-idx=\"2\">\n    <title>REUSABLE OFFCUT #2 | 460.0 x 300.0 mm at (1657.0, 1193.5)</title>\n    <rect class=\"offcut-rect\" x=\"1657.00\" y=\"6.50\" width=\"460.00\" height=\"300.00\" fill=\"#dcfce7\" stroke=\"#16a34a\" stroke-width=\"3\" stroke-dasharray=\"14,8\" />\n    <text x=\"1887.00\" y=\"156.50\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#15803d\">OFFCUT 460×300</text>\n  </g>\n  <g class=\"offcut-group\" data-offcut-idx=\"3\">\n    <title>REUSABLE OFFCUT #3 | 460.0 x 300.0 mm at (2120.5, 1193.5)</title>\n    <rect class=\"offcut-rect\" x=\"2120.50\" y=\"6.50\" width=\"460.00\" height=\"300.00\" fill=\"#dcfce7\" stroke=\"#16a34a\" stroke-width=\"3\" stroke-dasharray=\"14,8\" />\n    <text x=\"2350.50\" y=\"156.50\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#15803d\">OFFCUT 460×300</text>\n  </g>\n  <g class=\"offcut-group\" data-offcut-idx=\"4\">\n    <title>REUSABLE OFFCUT #4 | 459.5 x 1480.0 mm at (2584.0, 10.0)</title>\n    <rect class=\"offcut-rect\" x=\"2584.00\" y=\"10.00\" width=\"459.50\" height=\"1480.00\" fill=\"#dcfce7\" stroke=\"#16a34a\" stroke-width=\"3\" stroke-dasharray=\"14,8\" />\n    <text x=\"2813.75\" y=\"750.00\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#15803d\">OFFCUT 460×1480</text>\n  </g>\n  <g class=\"part-group\" data-part-id=\"TRANSOM-B#5\" data-strip=\"1\" data-block=\"1\">\n    <title>Part: TRANSOM-B#5 | Size: 460.00 × 1180.00 mm | Pos: (10.00, 10.00) | Rotated: true | Strip 1, Block 1</title>\n    <rect class=\"part-rect\" x=\"10.00\" y=\"310.00\" width=\"460.00\" height=\"1180.00\" fill=\"#e0f2fe\" stroke=\"#0369a1\" stroke-width=\"2.5\" />\n    <text x=\"240.00\" y=\"881.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#0c4a6e\">TRANSOM-B#5 [90°]</text>\n    <text x=\"240.00\" y=\"923.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"26.0\" fill=\"#0369a1\">460 × 1180</text>\n  </g>\n  <g class=\"part-group\" data-part-id=\"TRANSOM-B#4\" data-strip=\"2\" data-block=\"1\">\n    <title>Part: TRANSOM-B#4 | Size: 1180.00 × 460.00 mm | Pos: (473.50, 10.00) | Rotated: false | Strip 2, Block 1</title>\n    <rect class=\"part-rect\" x=\"473.50\" y=\"1030.00\" width=\"1180.00\" height=\"460.00\" fill=\"#e0f2fe\" stroke=\"#0369a1\" stroke-width=\"2.5\" />\n    <text x=\"1063.50\" y=\"1241.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#0c4a6e\">TRANSOM-B#4</text>\n    <text x=\"1063.50\" y=\"1283.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"26.0\" fill=\"#0369a1\">1180 × 460</text>\n  </g>\n  <g class=\"part-group\" data-part-id=\"TRANSOM-B#3\" data-strip=\"2\" data-block=\"2\">\n    <title>Part: TRANSOM-B#3 | Size: 1180.00 × 460.00 mm | Pos: (473.50, 473.50) | Rotated: false | Strip 2, Block 2</title>\n    <rect class=\"part-rect\" x=\"473.50\" y=\"566.50\" width=\"1180.00\" height=\"460.00\" fill=\"#e0f2fe\" stroke=\"#0369a1\" stroke-width=\"2.5\" />\n    <text x=\"1063.50\" y=\"778.30\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#0c4a6e\">TRANSOM-B#3</text>\n    <text x=\"1063.50\" y=\"820.30\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"26.0\" fill=\"#0369a1\">1180 × 460</text>\n  </g>\n  <g class=\"part-group\" data-part-id=\"TRANSOM-B#6\" data-strip=\"2\" data-block=\"3\">\n    <title>Part: TRANSOM-B#6 | Size: 1180.00 × 460.00 mm | Pos: (473.50, 937.00) | Rotated: false | Strip 2, Block 3</title>\n    <rect class=\"part-rect\" x=\"473.50\" y=\"103.00\" width=\"1180.00\" height=\"460.00\" fill=\"#e0f2fe\" stroke=\"#0369a1\" stroke-width=\"2.5\" />\n    <text x=\"1063.50\" y=\"314.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#0c4a6e\">TRANSOM-B#6</text>\n    <text x=\"1063.50\" y=\"356.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"26.0\" fill=\"#0369a1\">1180 × 460</text>\n  </g>\n  <g class=\"part-group\" data-part-id=\"TRANSOM-B#1\" data-strip=\"3\" data-block=\"1\">\n    <title>Part: TRANSOM-B#1 | Size: 460.00 × 1180.00 mm | Pos: (1657.00, 10.00) | Rotated: true | Strip 3, Block 1</title>\n    <rect class=\"part-rect\" x=\"1657.00\" y=\"310.00\" width=\"460.00\" height=\"1180.00\" fill=\"#e0f2fe\" stroke=\"#0369a1\" stroke-width=\"2.5\" />\n    <text x=\"1887.00\" y=\"881.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#0c4a6e\">TRANSOM-B#1 [90°]</text>\n    <text x=\"1887.00\" y=\"923.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"26.0\" fill=\"#0369a1\">460 × 1180</text>\n  </g>\n  <g class=\"part-group\" data-part-id=\"TRANSOM-B#2\" data-strip=\"4\" data-block=\"1\">\n    <title>Part: TRANSOM-B#2 | Size: 460.00 × 1180.00 mm | Pos: (2120.50, 10.00) | Rotated: true | Strip 4, Block 1</title>\n    <rect class=\"part-rect\" x=\"2120.50\" y=\"310.00\" width=\"460.00\" height=\"1180.00\" fill=\"#e0f2fe\" stroke=\"#0369a1\" stroke-width=\"2.5\" />\n    <text x=\"2350.50\" y=\"881.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"34.0\" font-weight=\"700\" fill=\"#0c4a6e\">TRANSOM-B#2 [90°]</text>\n    <text x=\"2350.50\" y=\"923.80\" text-anchor=\"middle\" dominant-baseline=\"middle\" font-size=\"26.0\" fill=\"#0369a1\">460 × 1180</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"1\" x1=\"471.75\" y1=\"1490.00\" x2=\"471.75\" y2=\"10.00\" stroke=\"#dc2626\" stroke-width=\"4.5\">\n    <title>Cut #1 (Stage 1: Vertical Rip) | (471.8, 10.0) -> (471.8, 1490.0)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"471.75\" cy=\"750.00\" r=\"16\" fill=\"#dc2626\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"471.75\" y=\"750.00\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">1</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"2\" x1=\"1655.25\" y1=\"1490.00\" x2=\"1655.25\" y2=\"10.00\" stroke=\"#dc2626\" stroke-width=\"4.5\">\n    <title>Cut #2 (Stage 1: Vertical Rip) | (1655.2, 10.0) -> (1655.2, 1490.0)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"1655.25\" cy=\"750.00\" r=\"16\" fill=\"#dc2626\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"1655.25\" y=\"750.00\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">2</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"3\" x1=\"2118.75\" y1=\"1490.00\" x2=\"2118.75\" y2=\"10.00\" stroke=\"#dc2626\" stroke-width=\"4.5\">\n    <title>Cut #3 (Stage 1: Vertical Rip) | (2118.8, 10.0) -> (2118.8, 1490.0)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"2118.75\" cy=\"750.00\" r=\"16\" fill=\"#dc2626\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"2118.75\" y=\"750.00\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">3</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"4\" x1=\"2582.25\" y1=\"1490.00\" x2=\"2582.25\" y2=\"10.00\" stroke=\"#dc2626\" stroke-width=\"4.5\">\n    <title>Cut #4 (Stage 1: Vertical Rip) | (2582.2, 10.0) -> (2582.2, 1490.0)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"2582.25\" cy=\"750.00\" r=\"16\" fill=\"#dc2626\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"2582.25\" y=\"750.00\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">4</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"5\" x1=\"10.00\" y1=\"308.25\" x2=\"470.00\" y2=\"308.25\" stroke=\"#ea580c\" stroke-width=\"3.5\">\n    <title>Cut #5 (Stage 2: Horizontal Crosscut) | (10.0, 1191.8) -> (470.0, 1191.8)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"240.00\" cy=\"308.25\" r=\"16\" fill=\"#ea580c\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"240.00\" y=\"308.25\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">5</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"6\" x1=\"473.50\" y1=\"1028.25\" x2=\"1653.50\" y2=\"1028.25\" stroke=\"#ea580c\" stroke-width=\"3.5\">\n    <title>Cut #6 (Stage 2: Horizontal Crosscut) | (473.5, 471.8) -> (1653.5, 471.8)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"1063.50\" cy=\"1028.25\" r=\"16\" fill=\"#ea580c\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"1063.50\" y=\"1028.25\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">6</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"7\" x1=\"473.50\" y1=\"564.75\" x2=\"1653.50\" y2=\"564.75\" stroke=\"#ea580c\" stroke-width=\"3.5\">\n    <title>Cut #7 (Stage 2: Horizontal Crosscut) | (473.5, 935.2) -> (1653.5, 935.2)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"1063.50\" cy=\"564.75\" r=\"16\" fill=\"#ea580c\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"1063.50\" y=\"564.75\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">7</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"8\" x1=\"473.50\" y1=\"101.25\" x2=\"1653.50\" y2=\"101.25\" stroke=\"#ea580c\" stroke-width=\"3.5\">\n    <title>Cut #8 (Stage 2: Horizontal Crosscut) | (473.5, 1398.8) -> (1653.5, 1398.8)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"1063.50\" cy=\"101.25\" r=\"16\" fill=\"#ea580c\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"1063.50\" y=\"101.25\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">8</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"9\" x1=\"1657.00\" y1=\"308.25\" x2=\"2117.00\" y2=\"308.25\" stroke=\"#ea580c\" stroke-width=\"3.5\">\n    <title>Cut #9 (Stage 2: Horizontal Crosscut) | (1657.0, 1191.8) -> (2117.0, 1191.8)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"1887.00\" cy=\"308.25\" r=\"16\" fill=\"#ea580c\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"1887.00\" y=\"308.25\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">9</text>\n  </g>\n  <line class=\"cut-line\" data-cut-seq=\"10\" x1=\"2120.50\" y1=\"308.25\" x2=\"2580.50\" y2=\"308.25\" stroke=\"#ea580c\" stroke-width=\"3.5\">\n    <title>Cut #10 (Stage 2: Horizontal Crosscut) | (2120.5, 1191.8) -> (2580.5, 1191.8)</title>\n  </line>\n  <g pointer-events=\"none\">\n    <circle cx=\"2350.50\" cy=\"308.25\" r=\"16\" fill=\"#ea580c\" stroke=\"#ffffff\" stroke-width=\"2\" />\n    <text x=\"2350.50\" y=\"308.25\" text-anchor=\"middle\" dominant-baseline=\"central\" font-size=\"16\" font-weight=\"700\" fill=\"#ffffff\">10</text>\n  </g>\n  <g transform=\"translate(0, 1595.00)\" font-size=\"24\" font-weight=\"600\">\n    <line x1=\"0\" y1=\"0\" x2=\"40\" y2=\"0\" stroke=\"#dc2626\" stroke-width=\"5\" />\n    <text x=\"50\" y=\"8\" fill=\"#0f172a\">Stage 1 Rip</text>\n    <line x1=\"250\" y1=\"0\" x2=\"290\" y2=\"0\" stroke=\"#ea580c\" stroke-width=\"4\" />\n    <text x=\"300\" y=\"8\" fill=\"#0f172a\">Stage 2 Crosscut</text>\n    <line x1=\"560\" y1=\"0\" x2=\"600\" y2=\"0\" stroke=\"#7c3aed\" stroke-width=\"3.5\" />\n    <text x=\"610\" y=\"8\" fill=\"#0f172a\">Stage 3 Subcut</text>\n    <rect x=\"850\" y=\"-14\" width=\"36\" height=\"24\" fill=\"#dcfce7\" stroke=\"#16a34a\" stroke-width=\"2.5\" stroke-dasharray=\"6,4\" />\n    <text x=\"896\" y=\"8\" fill=\"#15803d\">Reusable Offcut</text>\n  </g>\n</g>\n</svg>\n"
    }
  ]
}
```
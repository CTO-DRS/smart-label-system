# EPL2 / ZPL command reference used by `sls_printing`

Every command the encoder emits comes from these sources. Page numbers are the
printed page numbers of each guide.

**EPL2:** Zebra, *EPL Programming Guide*, part 14245L-003 Rev. A (2013).
Official URL: <https://www.zebra.com/content/dam/support-dam/en/documentation/unrestricted/guide/software/epl2-pm-en.pdf>
(the copy read for this work was the identical 14245L-003 Rev. A archived at
<https://ia801905.us.archive.org/30/items/manualsonline-id-f0dbe579-baa4-4276-8784-c40cba6c47d8/f0dbe579-baa4-4276-8784-c40cba6c47d8.pdf>,
because zebra.com returned an HTML stub to the build machine).

**GW polarity:** Zebra KB "Details related to the GW EPL Command",
<https://cpws.zebra.com/cpws/docs/eltron/gw_command.htm>: "In the binary data,
a 1 = white dot and 0 = black dot … The most significant bit in each byte
represents the left most dot." Its 16×16 box example is reproduced
byte-for-byte in `epl2_builder_test.dart`.

**ZPL:** Zebra, *ZPL II Programming Guide*, 45541L-004 Rev. A (2006),
copy at <https://www.servopack.de/support/zebra/ZPLII-Prog.pdf>.

**Windows RAW printing:** Microsoft, "How to send raw data to a printer by
using the Win32 API" (OpenPrinter / StartDocPrinter with `pDatatype = "RAW"` /
WritePrinter), <https://learn.microsoft.com/troubleshoot/windows/win32/win32-raw-data-to-printer>.

## EPL2 commands

| Cmd | Syntax | Used for | Range checked | Page |
|---|---|---|---|---|
| line end | LF only; CR is ignored | every line | — | 23 |
| (LF) | blank line before `N` | job start | — | 122 |
| `N` | `N` | clear image buffer; config commands must come before it | — | 122 |
| `q` | `qp1` | label width (dots) | 8–9999 | 137–138 |
| `Q` | `Qp1,p2[,±p3]` | length; gap `Qp1,p2`, black line `Qp1,Bp2+p3`, continuous `Qp1,0` | p1 0–65535; p2 16–240 (203 dpi) / 18–240 (300 dpi) | 139–141 |
| `S` | `Sp1` | speed; 2844: 2=2.0, 3=2.5, 4=3.5 ips | 0–6 (table span) | 144 |
| `D` | `Dp1` | density | 0–15 (2844 default 10) | 88 |
| `ZT`/`ZB` | `Zp1` | print direction | T/B | 170 |
| `R` | `Rp1,p2` | reference point (overrides `q`) | ≥0 | 143 |
| `A` | `Ap1,p2,p3,p4,p5,p6,p7,"DATA"` | text: rotation 0–3, fonts 1–5, h-mult 1–6/8, v-mult 1–9, N/R | yes | 43–44 |
| `B` | `Bp1,…,p8,"DATA"` | 1-D bar codes, Table 1 types and narrow ranges, wide 2–30, human readable B/N | yes | 52–53 |
| `LO` | `LOp1,p2,p3,p4` | black line / filled rectangle | ≥1 dot | 118 |
| `LE` | `LEp1,p2,p3,p4` | XOR line | ≥1 dot | 117 |
| `X` | `Xp1,p2,p3,p4,p5` | box: start, thickness, end | ≥1 | 168 |
| `GW` | `GWp1,p2,p3,p4,DATA` | bitmap: p3 = bytes/row, p4 = rows, p3×p4 raw bytes | ≥0 | 110 |
| `P` | `Pp1[,p2]` | print | 1–65535 | 135 |
| `xa` | `xa` | AutoSense label/gap | — | 167 |
| `U` | `U` | print configuration label | — | 148 |
| `UQ` | `UQ` | configuration to host over RS-232 | — | 158 |

`"DATA"` escaping: `\"` for `"` and `\\` for `\` (pp.22, 44, 52). Fonts 1–5
are single-byte code page 437 by default (`I8,0,001`, pp.31, 112–113), so the
app sends **only printable ASCII** natively; anything else is a bitmap.

Font cells (dots, p.44): 203 dpi 8×12, 10×16, 12×20, 14×24, 32×48; 300 dpi
12×20, 16×28, 20×36, 24×44, 48×80. Font 5 is upper case only (p.45).

Bar code types used (Table 1, p.53): Code 128 auto `1` (narrow 1–10),
Code 39 `3` (1–10, wide used), EAN-13 `E30`, EAN-8 `E80`, UPC-A `UA0` (narrow 2–4).
The guide does not say whether EAN/UPC data must include the check digit; the
encoder sends the data **without** it (12/7/11 digits). This is item H-10 of
the hardware checklist.

QR: "only offered with Japanese Character bar code printer configurations"
(p.34) → always a bitmap.

Order: "The printer will process lines, text, boxes, and most bar codes in
command sequence … then graphics last" (p.34) → the planner rasterizes any
native element whose dots overlap a `GW` block.

## Image memory

The image buffer is `ceil(q/8) × Q` bytes. TLP 2844 standard: 256 KB SRAM
(configurable per printer in the app). A 104 × 279 mm label at 203 dpi needs
832/8 × 2232 = 232 128 bytes.

## ZPL commands (basic encoder, not for the TLP 2844)

`~SD` darkness 00–30 (p.252), `^XA`/`^XZ` (pp.279, 283), `^PW` (249), `^LL`
(218), `^LH` (217), `^MN` N/Y/M (228), `^PR` (245), `^FO` (146), `^A0` (12),
`^FH` hex indicator `_` (141), `^FD`/`^FS` (61, 149), `^BY` (103), `^BC` (47),
`^B3` (22), `^BE` (63), `^B8` (35), `^BU` (97), `^GB` (155), `^GFA` with
1 = black (160–161), `^PQ` (244).

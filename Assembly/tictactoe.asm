# Seven-segment display: latest AI response time in CPU cycles (hexadecimal).
# Human input waiting and OLED rendering are outside the timed interval.
.data 0x10010000
board: .space 32

# Eight triples of byte offsets into board.
lines: .byte 0,1,2,3,4,5,6,7,8,0,3,6,1,4,7,2,5,8,0,4,8,2,4,6
.space 8

# 15 rows, 15 bits per row. Bit 0 is the leftmost pixel.
x_sprite: .half 0x4001,0x2002,0x1004,0x0808,0x0410,0x0220,0x0140,0x0080,0x0140,0x0220,0x0410,0x0808,0x1004,0x2002,0x4001
.space 2
o_sprite: .half 0x03e0,0x0c18,0x1004,0x2002,0x2002,0x4001,0x4001,0x4001,0x4001,0x4001,0x2002,0x2002,0x1004,0x0c18,0x03e0
.space 2

# Generated table: sorted by occupied-square count, then unsigned key.
# Each record: board low byte, board high byte, unsigned move byte.
# Explicit .byte directives prevent assembler halfword auto-alignment.
lookup_groups:
    .half 0, 8 # 2 moves played (including centre)
    .half 8, 168 # 4 moves played (including centre)
    .half 176, 444 # 6 moves played (including centre)
    .half 620, 92 # 8 moves played (including centre)
lookup_table:
    .byte 0x01, 0x00, 1 # board 0x0001; 2 moves played
    .byte 0x04, 0x00, 0 # board 0x0004; 2 moves played
    .byte 0x10, 0x00, 0 # board 0x0010; 2 moves played
    .byte 0x40, 0x00, 0 # board 0x0040; 2 moves played
    .byte 0x00, 0x01, 0 # board 0x0100; 2 moves played
    .byte 0x00, 0x04, 0 # board 0x0400; 2 moves played
    .byte 0x00, 0x10, 0 # board 0x1000; 2 moves played
    .byte 0x00, 0x40, 0 # board 0x4000; 2 moves played
    .byte 0x16, 0x00, 3 # board 0x0016; 4 moves played
    .byte 0x19, 0x00, 3 # board 0x0019; 4 moves played
    .byte 0x25, 0x00, 3 # board 0x0025; 4 moves played
    .byte 0x46, 0x00, 2 # board 0x0046; 4 moves played
    .byte 0x49, 0x00, 6 # board 0x0049; 4 moves played
    .byte 0x52, 0x00, 1 # board 0x0052; 4 moves played
    .byte 0x58, 0x00, 0 # board 0x0058; 4 moves played
    .byte 0x61, 0x00, 6 # board 0x0061; 4 moves played
    .byte 0x64, 0x00, 0 # board 0x0064; 4 moves played
    .byte 0x85, 0x00, 2 # board 0x0085; 4 moves played
    .byte 0x91, 0x00, 1 # board 0x0091; 4 moves played
    .byte 0x94, 0x00, 0 # board 0x0094; 4 moves played
    .byte 0x06, 0x01, 2 # board 0x0106; 4 moves played
    .byte 0x09, 0x01, 2 # board 0x0109; 4 moves played
    .byte 0x12, 0x01, 8 # board 0x0112; 4 moves played
    .byte 0x18, 0x01, 7 # board 0x0118; 4 moves played
    .byte 0x21, 0x01, 1 # board 0x0121; 4 moves played
    .byte 0x24, 0x01, 0 # board 0x0124; 4 moves played
    .byte 0x42, 0x01, 1 # board 0x0142; 4 moves played
    .byte 0x48, 0x01, 0 # board 0x0148; 4 moves played
    .byte 0x60, 0x01, 0 # board 0x0160; 4 moves played
    .byte 0x81, 0x01, 1 # board 0x0181; 4 moves played
    .byte 0x84, 0x01, 0 # board 0x0184; 4 moves played
    .byte 0x90, 0x01, 8 # board 0x0190; 4 moves played
    .byte 0x05, 0x02, 2 # board 0x0205; 4 moves played
    .byte 0x11, 0x02, 1 # board 0x0211; 4 moves played
    .byte 0x14, 0x02, 0 # board 0x0214; 4 moves played
    .byte 0x41, 0x02, 6 # board 0x0241; 4 moves played
    .byte 0x44, 0x02, 2 # board 0x0244; 4 moves played
    .byte 0x50, 0x02, 0 # board 0x0250; 4 moves played
    .byte 0x06, 0x04, 3 # board 0x0406; 4 moves played
    .byte 0x09, 0x04, 3 # board 0x0409; 4 moves played
    .byte 0x12, 0x04, 1 # board 0x0412; 4 moves played
    .byte 0x18, 0x04, 0 # board 0x0418; 4 moves played
    .byte 0x21, 0x04, 3 # board 0x0421; 4 moves played
    .byte 0x24, 0x04, 5 # board 0x0424; 4 moves played
    .byte 0x42, 0x04, 1 # board 0x0442; 4 moves played
    .byte 0x48, 0x04, 0 # board 0x0448; 4 moves played
    .byte 0x60, 0x04, 0 # board 0x0460; 4 moves played
    .byte 0x81, 0x04, 1 # board 0x0481; 4 moves played
    .byte 0x84, 0x04, 0 # board 0x0484; 4 moves played
    .byte 0x90, 0x04, 0 # board 0x0490; 4 moves played
    .byte 0x02, 0x05, 1 # board 0x0502; 4 moves played
    .byte 0x08, 0x05, 0 # board 0x0508; 4 moves played
    .byte 0x20, 0x05, 0 # board 0x0520; 4 moves played
    .byte 0x80, 0x05, 1 # board 0x0580; 4 moves played
    .byte 0x01, 0x06, 3 # board 0x0601; 4 moves played
    .byte 0x04, 0x06, 0 # board 0x0604; 4 moves played
    .byte 0x10, 0x06, 0 # board 0x0610; 4 moves played
    .byte 0x40, 0x06, 0 # board 0x0640; 4 moves played
    .byte 0x05, 0x08, 2 # board 0x0805; 4 moves played
    .byte 0x11, 0x08, 1 # board 0x0811; 4 moves played
    .byte 0x14, 0x08, 0 # board 0x0814; 4 moves played
    .byte 0x41, 0x08, 1 # board 0x0841; 4 moves played
    .byte 0x44, 0x08, 0 # board 0x0844; 4 moves played
    .byte 0x50, 0x08, 7 # board 0x0850; 4 moves played
    .byte 0x01, 0x09, 1 # board 0x0901; 4 moves played
    .byte 0x04, 0x09, 0 # board 0x0904; 4 moves played
    .byte 0x10, 0x09, 8 # board 0x0910; 4 moves played
    .byte 0x40, 0x09, 0 # board 0x0940; 4 moves played
    .byte 0x06, 0x10, 2 # board 0x1006; 4 moves played
    .byte 0x09, 0x10, 3 # board 0x1009; 4 moves played
    .byte 0x12, 0x10, 3 # board 0x1012; 4 moves played
    .byte 0x18, 0x10, 3 # board 0x1018; 4 moves played
    .byte 0x21, 0x10, 3 # board 0x1021; 4 moves played
    .byte 0x24, 0x10, 0 # board 0x1024; 4 moves played
    .byte 0x42, 0x10, 1 # board 0x1042; 4 moves played
    .byte 0x48, 0x10, 0 # board 0x1048; 4 moves played
    .byte 0x60, 0x10, 0 # board 0x1060; 4 moves played
    .byte 0x81, 0x10, 2 # board 0x1081; 4 moves played
    .byte 0x84, 0x10, 0 # board 0x1084; 4 moves played
    .byte 0x90, 0x10, 0 # board 0x1090; 4 moves played
    .byte 0x02, 0x11, 1 # board 0x1102; 4 moves played
    .byte 0x08, 0x11, 0 # board 0x1108; 4 moves played
    .byte 0x20, 0x11, 0 # board 0x1120; 4 moves played
    .byte 0x80, 0x11, 0 # board 0x1180; 4 moves played
    .byte 0x01, 0x12, 2 # board 0x1201; 4 moves played
    .byte 0x04, 0x12, 0 # board 0x1204; 4 moves played
    .byte 0x10, 0x12, 0 # board 0x1210; 4 moves played
    .byte 0x40, 0x12, 2 # board 0x1240; 4 moves played
    .byte 0x02, 0x14, 8 # board 0x1402; 4 moves played
    .byte 0x08, 0x14, 8 # board 0x1408; 4 moves played
    .byte 0x20, 0x14, 8 # board 0x1420; 4 moves played
    .byte 0x80, 0x14, 5 # board 0x1480; 4 moves played
    .byte 0x00, 0x16, 3 # board 0x1600; 4 moves played
    .byte 0x01, 0x18, 2 # board 0x1801; 4 moves played
    .byte 0x04, 0x18, 0 # board 0x1804; 4 moves played
    .byte 0x10, 0x18, 0 # board 0x1810; 4 moves played
    .byte 0x40, 0x18, 0 # board 0x1840; 4 moves played
    .byte 0x00, 0x19, 0 # board 0x1900; 4 moves played
    .byte 0x05, 0x20, 2 # board 0x2005; 4 moves played
    .byte 0x11, 0x20, 1 # board 0x2011; 4 moves played
    .byte 0x14, 0x20, 0 # board 0x2014; 4 moves played
    .byte 0x41, 0x20, 1 # board 0x2041; 4 moves played
    .byte 0x44, 0x20, 6 # board 0x2044; 4 moves played
    .byte 0x50, 0x20, 0 # board 0x2050; 4 moves played
    .byte 0x01, 0x21, 1 # board 0x2101; 4 moves played
    .byte 0x04, 0x21, 6 # board 0x2104; 4 moves played
    .byte 0x10, 0x21, 1 # board 0x2110; 4 moves played
    .byte 0x40, 0x21, 0 # board 0x2140; 4 moves played
    .byte 0x01, 0x24, 1 # board 0x2401; 4 moves played
    .byte 0x04, 0x24, 0 # board 0x2404; 4 moves played
    .byte 0x10, 0x24, 0 # board 0x2410; 4 moves played
    .byte 0x40, 0x24, 0 # board 0x2440; 4 moves played
    .byte 0x00, 0x25, 0 # board 0x2500; 4 moves played
    .byte 0x06, 0x40, 3 # board 0x4006; 4 moves played
    .byte 0x09, 0x40, 2 # board 0x4009; 4 moves played
    .byte 0x12, 0x40, 5 # board 0x4012; 4 moves played
    .byte 0x18, 0x40, 5 # board 0x4018; 4 moves played
    .byte 0x21, 0x40, 1 # board 0x4021; 4 moves played
    .byte 0x24, 0x40, 3 # board 0x4024; 4 moves played
    .byte 0x42, 0x40, 1 # board 0x4042; 4 moves played
    .byte 0x48, 0x40, 0 # board 0x4048; 4 moves played
    .byte 0x60, 0x40, 0 # board 0x4060; 4 moves played
    .byte 0x81, 0x40, 1 # board 0x4081; 4 moves played
    .byte 0x84, 0x40, 0 # board 0x4084; 4 moves played
    .byte 0x90, 0x40, 5 # board 0x4090; 4 moves played
    .byte 0x02, 0x41, 2 # board 0x4102; 4 moves played
    .byte 0x08, 0x41, 2 # board 0x4108; 4 moves played
    .byte 0x20, 0x41, 0 # board 0x4120; 4 moves played
    .byte 0x80, 0x41, 2 # board 0x4180; 4 moves played
    .byte 0x01, 0x42, 1 # board 0x4201; 4 moves played
    .byte 0x04, 0x42, 2 # board 0x4204; 4 moves played
    .byte 0x10, 0x42, 1 # board 0x4210; 4 moves played
    .byte 0x40, 0x42, 0 # board 0x4240; 4 moves played
    .byte 0x02, 0x44, 7 # board 0x4402; 4 moves played
    .byte 0x08, 0x44, 7 # board 0x4408; 4 moves played
    .byte 0x20, 0x44, 7 # board 0x4420; 4 moves played
    .byte 0x80, 0x44, 5 # board 0x4480; 4 moves played
    .byte 0x00, 0x46, 3 # board 0x4600; 4 moves played
    .byte 0x01, 0x48, 1 # board 0x4801; 4 moves played
    .byte 0x04, 0x48, 0 # board 0x4804; 4 moves played
    .byte 0x10, 0x48, 5 # board 0x4810; 4 moves played
    .byte 0x40, 0x48, 1 # board 0x4840; 4 moves played
    .byte 0x00, 0x49, 2 # board 0x4900; 4 moves played
    .byte 0x02, 0x50, 6 # board 0x5002; 4 moves played
    .byte 0x08, 0x50, 6 # board 0x5008; 4 moves played
    .byte 0x20, 0x50, 6 # board 0x5020; 4 moves played
    .byte 0x80, 0x50, 5 # board 0x5080; 4 moves played
    .byte 0x00, 0x52, 3 # board 0x5200; 4 moves played
    .byte 0x00, 0x58, 0 # board 0x5800; 4 moves played
    .byte 0x01, 0x60, 1 # board 0x6001; 4 moves played
    .byte 0x04, 0x60, 0 # board 0x6004; 4 moves played
    .byte 0x10, 0x60, 1 # board 0x6010; 4 moves played
    .byte 0x40, 0x60, 1 # board 0x6040; 4 moves played
    .byte 0x00, 0x61, 1 # board 0x6100; 4 moves played
    .byte 0x00, 0x64, 1 # board 0x6400; 4 moves played
    .byte 0x05, 0x80, 2 # board 0x8005; 4 moves played
    .byte 0x11, 0x80, 1 # board 0x8011; 4 moves played
    .byte 0x14, 0x80, 0 # board 0x8014; 4 moves played
    .byte 0x41, 0x80, 6 # board 0x8041; 4 moves played
    .byte 0x44, 0x80, 0 # board 0x8044; 4 moves played
    .byte 0x50, 0x80, 0 # board 0x8050; 4 moves played
    .byte 0x01, 0x81, 6 # board 0x8101; 4 moves played
    .byte 0x04, 0x81, 0 # board 0x8104; 4 moves played
    .byte 0x10, 0x81, 0 # board 0x8110; 4 moves played
    .byte 0x40, 0x81, 0 # board 0x8140; 4 moves played
    .byte 0x01, 0x84, 3 # board 0x8401; 4 moves played
    .byte 0x04, 0x84, 0 # board 0x8404; 4 moves played
    .byte 0x10, 0x84, 0 # board 0x8410; 4 moves played
    .byte 0x40, 0x84, 0 # board 0x8440; 4 moves played
    .byte 0x00, 0x85, 0 # board 0x8500; 4 moves played
    .byte 0x01, 0x90, 2 # board 0x9001; 4 moves played
    .byte 0x04, 0x90, 0 # board 0x9004; 4 moves played
    .byte 0x10, 0x90, 0 # board 0x9010; 4 moves played
    .byte 0x40, 0x90, 0 # board 0x9040; 4 moves played
    .byte 0x00, 0x91, 0 # board 0x9100; 4 moves played
    .byte 0x00, 0x94, 0 # board 0x9400; 4 moves played
    .byte 0x5a, 0x01, 7 # board 0x015a; 6 moves played
    .byte 0x66, 0x01, 6 # board 0x0166; 6 moves played
    .byte 0x69, 0x01, 6 # board 0x0169; 6 moves played
    .byte 0x96, 0x01, 6 # board 0x0196; 6 moves played
    .byte 0x99, 0x01, 7 # board 0x0199; 6 moves played
    .byte 0xa5, 0x01, 6 # board 0x01a5; 6 moves played
    .byte 0x56, 0x02, 8 # board 0x0256; 6 moves played
    .byte 0x59, 0x02, 7 # board 0x0259; 6 moves played
    .byte 0x65, 0x02, 6 # board 0x0265; 6 moves played
    .byte 0x5a, 0x04, 5 # board 0x045a; 6 moves played
    .byte 0x66, 0x04, 8 # board 0x0466; 6 moves played
    .byte 0x96, 0x04, 5 # board 0x0496; 6 moves played
    .byte 0x99, 0x04, 5 # board 0x0499; 6 moves played
    .byte 0xa5, 0x04, 5 # board 0x04a5; 6 moves played
    .byte 0x1a, 0x05, 7 # board 0x051a; 6 moves played
    .byte 0x26, 0x05, 8 # board 0x0526; 6 moves played
    .byte 0x29, 0x05, 7 # board 0x0529; 6 moves played
    .byte 0x4a, 0x05, 2 # board 0x054a; 6 moves played
    .byte 0x62, 0x05, 1 # board 0x0562; 6 moves played
    .byte 0x68, 0x05, 0 # board 0x0568; 6 moves played
    .byte 0x86, 0x05, 8 # board 0x0586; 6 moves played
    .byte 0x89, 0x05, 7 # board 0x0589; 6 moves played
    .byte 0x92, 0x05, 8 # board 0x0592; 6 moves played
    .byte 0x98, 0x05, 7 # board 0x0598; 6 moves played
    .byte 0xa1, 0x05, 1 # board 0x05a1; 6 moves played
    .byte 0xa4, 0x05, 0 # board 0x05a4; 6 moves played
    .byte 0x16, 0x06, 3 # board 0x0616; 6 moves played
    .byte 0x19, 0x06, 3 # board 0x0619; 6 moves played
    .byte 0x25, 0x06, 3 # board 0x0625; 6 moves played
    .byte 0x46, 0x06, 8 # board 0x0646; 6 moves played
    .byte 0x52, 0x06, 1 # board 0x0652; 6 moves played
    .byte 0x58, 0x06, 0 # board 0x0658; 6 moves played
    .byte 0x64, 0x06, 8 # board 0x0664; 6 moves played
    .byte 0x56, 0x08, 8 # board 0x0856; 6 moves played
    .byte 0x59, 0x08, 7 # board 0x0859; 6 moves played
    .byte 0x16, 0x09, 3 # board 0x0916; 6 moves played
    .byte 0x19, 0x09, 7 # board 0x0919; 6 moves played
    .byte 0x46, 0x09, 2 # board 0x0946; 6 moves played
    .byte 0x49, 0x09, 2 # board 0x0949; 6 moves played
    .byte 0x52, 0x09, 8 # board 0x0952; 6 moves played
    .byte 0x58, 0x09, 7 # board 0x0958; 6 moves played
    .byte 0x85, 0x09, 2 # board 0x0985; 6 moves played
    .byte 0x91, 0x09, 1 # board 0x0991; 6 moves played
    .byte 0x94, 0x09, 0 # board 0x0994; 6 moves played
    .byte 0x45, 0x0a, 2 # board 0x0a45; 6 moves played
    .byte 0x51, 0x0a, 1 # board 0x0a51; 6 moves played
    .byte 0x54, 0x0a, 0 # board 0x0a54; 6 moves played
    .byte 0x5a, 0x10, 8 # board 0x105a; 6 moves played
    .byte 0x66, 0x10, 5 # board 0x1066; 6 moves played
    .byte 0x69, 0x10, 6 # board 0x1069; 6 moves played
    .byte 0x96, 0x10, 5 # board 0x1096; 6 moves played
    .byte 0x99, 0x10, 5 # board 0x1099; 6 moves played
    .byte 0xa5, 0x10, 5 # board 0x10a5; 6 moves played
    .byte 0x1a, 0x11, 8 # board 0x111a; 6 moves played
    .byte 0x26, 0x11, 3 # board 0x1126; 6 moves played
    .byte 0x29, 0x11, 6 # board 0x1129; 6 moves played
    .byte 0x4a, 0x11, 2 # board 0x114a; 6 moves played
    .byte 0x62, 0x11, 1 # board 0x1162; 6 moves played
    .byte 0x68, 0x11, 0 # board 0x1168; 6 moves played
    .byte 0x86, 0x11, 2 # board 0x1186; 6 moves played
    .byte 0x89, 0x11, 2 # board 0x1189; 6 moves played
    .byte 0x92, 0x11, 6 # board 0x1192; 6 moves played
    .byte 0x98, 0x11, 8 # board 0x1198; 6 moves played
    .byte 0xa1, 0x11, 6 # board 0x11a1; 6 moves played
    .byte 0xa4, 0x11, 0 # board 0x11a4; 6 moves played
    .byte 0x16, 0x12, 3 # board 0x1216; 6 moves played
    .byte 0x19, 0x12, 3 # board 0x1219; 6 moves played
    .byte 0x25, 0x12, 3 # board 0x1225; 6 moves played
    .byte 0x46, 0x12, 2 # board 0x1246; 6 moves played
    .byte 0x49, 0x12, 6 # board 0x1249; 6 moves played
    .byte 0x52, 0x12, 8 # board 0x1252; 6 moves played
    .byte 0x58, 0x12, 0 # board 0x1258; 6 moves played
    .byte 0x61, 0x12, 6 # board 0x1261; 6 moves played
    .byte 0x64, 0x12, 0 # board 0x1264; 6 moves played
    .byte 0x1a, 0x14, 8 # board 0x141a; 6 moves played
    .byte 0x26, 0x14, 8 # board 0x1426; 6 moves played
    .byte 0x29, 0x14, 3 # board 0x1429; 6 moves played
    .byte 0x4a, 0x14, 2 # board 0x144a; 6 moves played
    .byte 0x62, 0x14, 1 # board 0x1462; 6 moves played
    .byte 0x68, 0x14, 0 # board 0x1468; 6 moves played
    .byte 0x86, 0x14, 5 # board 0x1486; 6 moves played
    .byte 0x89, 0x14, 5 # board 0x1489; 6 moves played
    .byte 0x92, 0x14, 5 # board 0x1492; 6 moves played
    .byte 0x98, 0x14, 5 # board 0x1498; 6 moves played
    .byte 0xa1, 0x14, 5 # board 0x14a1; 6 moves played
    .byte 0xa4, 0x14, 5 # board 0x14a4; 6 moves played
    .byte 0x0a, 0x15, 2 # board 0x150a; 6 moves played
    .byte 0x22, 0x15, 1 # board 0x1522; 6 moves played
    .byte 0x28, 0x15, 0 # board 0x1528; 6 moves played
    .byte 0x82, 0x15, 8 # board 0x1582; 6 moves played
    .byte 0x88, 0x15, 8 # board 0x1588; 6 moves played
    .byte 0xa0, 0x15, 8 # board 0x15a0; 6 moves played
    .byte 0x06, 0x16, 3 # board 0x1606; 6 moves played
    .byte 0x09, 0x16, 3 # board 0x1609; 6 moves played
    .byte 0x12, 0x16, 3 # board 0x1612; 6 moves played
    .byte 0x18, 0x16, 3 # board 0x1618; 6 moves played
    .byte 0x21, 0x16, 3 # board 0x1621; 6 moves played
    .byte 0x24, 0x16, 3 # board 0x1624; 6 moves played
    .byte 0x42, 0x16, 8 # board 0x1642; 6 moves played
    .byte 0x48, 0x16, 0 # board 0x1648; 6 moves played
    .byte 0x60, 0x16, 8 # board 0x1660; 6 moves played
    .byte 0x16, 0x18, 3 # board 0x1816; 6 moves played
    .byte 0x19, 0x18, 3 # board 0x1819; 6 moves played
    .byte 0x46, 0x18, 2 # board 0x1846; 6 moves played
    .byte 0x49, 0x18, 2 # board 0x1849; 6 moves played
    .byte 0x52, 0x18, 8 # board 0x1852; 6 moves played
    .byte 0x58, 0x18, 0 # board 0x1858; 6 moves played
    .byte 0x85, 0x18, 2 # board 0x1885; 6 moves played
    .byte 0x91, 0x18, 5 # board 0x1891; 6 moves played
    .byte 0x94, 0x18, 0 # board 0x1894; 6 moves played
    .byte 0x06, 0x19, 2 # board 0x1906; 6 moves played
    .byte 0x09, 0x19, 2 # board 0x1909; 6 moves played
    .byte 0x12, 0x19, 3 # board 0x1912; 6 moves played
    .byte 0x18, 0x19, 8 # board 0x1918; 6 moves played
    .byte 0x42, 0x19, 1 # board 0x1942; 6 moves played
    .byte 0x48, 0x19, 0 # board 0x1948; 6 moves played
    .byte 0x81, 0x19, 2 # board 0x1981; 6 moves played
    .byte 0x84, 0x19, 0 # board 0x1984; 6 moves played
    .byte 0x90, 0x19, 0 # board 0x1990; 6 moves played
    .byte 0x05, 0x1a, 2 # board 0x1a05; 6 moves played
    .byte 0x11, 0x1a, 3 # board 0x1a11; 6 moves played
    .byte 0x14, 0x1a, 0 # board 0x1a14; 6 moves played
    .byte 0x41, 0x1a, 2 # board 0x1a41; 6 moves played
    .byte 0x44, 0x1a, 0 # board 0x1a44; 6 moves played
    .byte 0x50, 0x1a, 0 # board 0x1a50; 6 moves played
    .byte 0x56, 0x20, 8 # board 0x2056; 6 moves played
    .byte 0x65, 0x20, 6 # board 0x2065; 6 moves played
    .byte 0x16, 0x21, 8 # board 0x2116; 6 moves played
    .byte 0x25, 0x21, 6 # board 0x2125; 6 moves played
    .byte 0x46, 0x21, 2 # board 0x2146; 6 moves played
    .byte 0x52, 0x21, 1 # board 0x2152; 6 moves played
    .byte 0x61, 0x21, 1 # board 0x2161; 6 moves played
    .byte 0x64, 0x21, 0 # board 0x2164; 6 moves played
    .byte 0x85, 0x21, 2 # board 0x2185; 6 moves played
    .byte 0x91, 0x21, 1 # board 0x2191; 6 moves played
    .byte 0x94, 0x21, 0 # board 0x2194; 6 moves played
    .byte 0x45, 0x22, 2 # board 0x2245; 6 moves played
    .byte 0x51, 0x22, 1 # board 0x2251; 6 moves played
    .byte 0x54, 0x22, 0 # board 0x2254; 6 moves played
    .byte 0x16, 0x24, 3 # board 0x2416; 6 moves played
    .byte 0x25, 0x24, 3 # board 0x2425; 6 moves played
    .byte 0x46, 0x24, 8 # board 0x2446; 6 moves played
    .byte 0x52, 0x24, 1 # board 0x2452; 6 moves played
    .byte 0x64, 0x24, 0 # board 0x2464; 6 moves played
    .byte 0x85, 0x24, 5 # board 0x2485; 6 moves played
    .byte 0x91, 0x24, 1 # board 0x2491; 6 moves played
    .byte 0x94, 0x24, 0 # board 0x2494; 6 moves played
    .byte 0x06, 0x25, 8 # board 0x2506; 6 moves played
    .byte 0x12, 0x25, 1 # board 0x2512; 6 moves played
    .byte 0x21, 0x25, 1 # board 0x2521; 6 moves played
    .byte 0x24, 0x25, 0 # board 0x2524; 6 moves played
    .byte 0x42, 0x25, 1 # board 0x2542; 6 moves played
    .byte 0x60, 0x25, 0 # board 0x2560; 6 moves played
    .byte 0x81, 0x25, 1 # board 0x2581; 6 moves played
    .byte 0x84, 0x25, 0 # board 0x2584; 6 moves played
    .byte 0x90, 0x25, 1 # board 0x2590; 6 moves played
    .byte 0x05, 0x26, 3 # board 0x2605; 6 moves played
    .byte 0x11, 0x26, 1 # board 0x2611; 6 moves played
    .byte 0x14, 0x26, 0 # board 0x2614; 6 moves played
    .byte 0x44, 0x26, 0 # board 0x2644; 6 moves played
    .byte 0x50, 0x26, 0 # board 0x2650; 6 moves played
    .byte 0x45, 0x28, 2 # board 0x2845; 6 moves played
    .byte 0x51, 0x28, 1 # board 0x2851; 6 moves played
    .byte 0x54, 0x28, 8 # board 0x2854; 6 moves played
    .byte 0x05, 0x29, 2 # board 0x2905; 6 moves played
    .byte 0x11, 0x29, 1 # board 0x2911; 6 moves played
    .byte 0x14, 0x29, 8 # board 0x2914; 6 moves played
    .byte 0x41, 0x29, 1 # board 0x2941; 6 moves played
    .byte 0x44, 0x29, 0 # board 0x2944; 6 moves played
    .byte 0x50, 0x29, 1 # board 0x2950; 6 moves played
    .byte 0x5a, 0x40, 7 # board 0x405a; 6 moves played
    .byte 0x66, 0x40, 6 # board 0x4066; 6 moves played
    .byte 0x69, 0x40, 6 # board 0x4069; 6 moves played
    .byte 0x96, 0x40, 5 # board 0x4096; 6 moves played
    .byte 0x99, 0x40, 5 # board 0x4099; 6 moves played
    .byte 0xa5, 0x40, 5 # board 0x40a5; 6 moves played
    .byte 0x26, 0x41, 6 # board 0x4126; 6 moves played
    .byte 0x29, 0x41, 3 # board 0x4129; 6 moves played
    .byte 0x4a, 0x41, 2 # board 0x414a; 6 moves played
    .byte 0x62, 0x41, 1 # board 0x4162; 6 moves played
    .byte 0x68, 0x41, 0 # board 0x4168; 6 moves played
    .byte 0x86, 0x41, 6 # board 0x4186; 6 moves played
    .byte 0x89, 0x41, 2 # board 0x4189; 6 moves played
    .byte 0xa1, 0x41, 1 # board 0x41a1; 6 moves played
    .byte 0xa4, 0x41, 6 # board 0x41a4; 6 moves played
    .byte 0x16, 0x42, 3 # board 0x4216; 6 moves played
    .byte 0x19, 0x42, 3 # board 0x4219; 6 moves played
    .byte 0x25, 0x42, 3 # board 0x4225; 6 moves played
    .byte 0x46, 0x42, 2 # board 0x4246; 6 moves played
    .byte 0x49, 0x42, 6 # board 0x4249; 6 moves played
    .byte 0x52, 0x42, 1 # board 0x4252; 6 moves played
    .byte 0x58, 0x42, 7 # board 0x4258; 6 moves played
    .byte 0x61, 0x42, 6 # board 0x4261; 6 moves played
    .byte 0x64, 0x42, 6 # board 0x4264; 6 moves played
    .byte 0x1a, 0x44, 7 # board 0x441a; 6 moves played
    .byte 0x26, 0x44, 7 # board 0x4426; 6 moves played
    .byte 0x29, 0x44, 7 # board 0x4429; 6 moves played
    .byte 0x4a, 0x44, 2 # board 0x444a; 6 moves played
    .byte 0x62, 0x44, 1 # board 0x4462; 6 moves played
    .byte 0x68, 0x44, 0 # board 0x4468; 6 moves played
    .byte 0x86, 0x44, 5 # board 0x4486; 6 moves played
    .byte 0x89, 0x44, 5 # board 0x4489; 6 moves played
    .byte 0x92, 0x44, 5 # board 0x4492; 6 moves played
    .byte 0x98, 0x44, 5 # board 0x4498; 6 moves played
    .byte 0xa1, 0x44, 5 # board 0x44a1; 6 moves played
    .byte 0xa4, 0x44, 5 # board 0x44a4; 6 moves played
    .byte 0x0a, 0x45, 2 # board 0x450a; 6 moves played
    .byte 0x22, 0x45, 1 # board 0x4522; 6 moves played
    .byte 0x28, 0x45, 0 # board 0x4528; 6 moves played
    .byte 0x82, 0x45, 1 # board 0x4582; 6 moves played
    .byte 0x88, 0x45, 7 # board 0x4588; 6 moves played
    .byte 0xa0, 0x45, 7 # board 0x45a0; 6 moves played
    .byte 0x06, 0x46, 3 # board 0x4606; 6 moves played
    .byte 0x09, 0x46, 3 # board 0x4609; 6 moves played
    .byte 0x12, 0x46, 3 # board 0x4612; 6 moves played
    .byte 0x18, 0x46, 3 # board 0x4618; 6 moves played
    .byte 0x21, 0x46, 3 # board 0x4621; 6 moves played
    .byte 0x24, 0x46, 3 # board 0x4624; 6 moves played
    .byte 0x42, 0x46, 7 # board 0x4642; 6 moves played
    .byte 0x48, 0x46, 7 # board 0x4648; 6 moves played
    .byte 0x60, 0x46, 0 # board 0x4660; 6 moves played
    .byte 0x16, 0x48, 3 # board 0x4816; 6 moves played
    .byte 0x19, 0x48, 5 # board 0x4819; 6 moves played
    .byte 0x46, 0x48, 2 # board 0x4846; 6 moves played
    .byte 0x49, 0x48, 2 # board 0x4849; 6 moves played
    .byte 0x52, 0x48, 5 # board 0x4852; 6 moves played
    .byte 0x58, 0x48, 7 # board 0x4858; 6 moves played
    .byte 0x85, 0x48, 2 # board 0x4885; 6 moves played
    .byte 0x91, 0x48, 5 # board 0x4891; 6 moves played
    .byte 0x94, 0x48, 0 # board 0x4894; 6 moves played
    .byte 0x06, 0x49, 2 # board 0x4906; 6 moves played
    .byte 0x09, 0x49, 2 # board 0x4909; 6 moves played
    .byte 0x42, 0x49, 2 # board 0x4942; 6 moves played
    .byte 0x48, 0x49, 2 # board 0x4948; 6 moves played
    .byte 0x81, 0x49, 2 # board 0x4981; 6 moves played
    .byte 0x84, 0x49, 0 # board 0x4984; 6 moves played
    .byte 0x05, 0x4a, 2 # board 0x4a05; 6 moves played
    .byte 0x11, 0x4a, 1 # board 0x4a11; 6 moves played
    .byte 0x14, 0x4a, 3 # board 0x4a14; 6 moves played
    .byte 0x41, 0x4a, 1 # board 0x4a41; 6 moves played
    .byte 0x44, 0x4a, 2 # board 0x4a44; 6 moves played
    .byte 0x50, 0x4a, 0 # board 0x4a50; 6 moves played
    .byte 0x1a, 0x50, 3 # board 0x501a; 6 moves played
    .byte 0x26, 0x50, 6 # board 0x5026; 6 moves played
    .byte 0x29, 0x50, 6 # board 0x5029; 6 moves played
    .byte 0x4a, 0x50, 2 # board 0x504a; 6 moves played
    .byte 0x62, 0x50, 1 # board 0x5062; 6 moves played
    .byte 0x68, 0x50, 0 # board 0x5068; 6 moves played
    .byte 0x86, 0x50, 5 # board 0x5086; 6 moves played
    .byte 0x89, 0x50, 5 # board 0x5089; 6 moves played
    .byte 0x92, 0x50, 5 # board 0x5092; 6 moves played
    .byte 0x98, 0x50, 5 # board 0x5098; 6 moves played
    .byte 0xa1, 0x50, 5 # board 0x50a1; 6 moves played
    .byte 0xa4, 0x50, 5 # board 0x50a4; 6 moves played
    .byte 0x0a, 0x51, 2 # board 0x510a; 6 moves played
    .byte 0x22, 0x51, 1 # board 0x5122; 6 moves played
    .byte 0x28, 0x51, 0 # board 0x5128; 6 moves played
    .byte 0x82, 0x51, 6 # board 0x5182; 6 moves played
    .byte 0x88, 0x51, 0 # board 0x5188; 6 moves played
    .byte 0xa0, 0x51, 6 # board 0x51a0; 6 moves played
    .byte 0x06, 0x52, 3 # board 0x5206; 6 moves played
    .byte 0x09, 0x52, 3 # board 0x5209; 6 moves played
    .byte 0x12, 0x52, 3 # board 0x5212; 6 moves played
    .byte 0x18, 0x52, 3 # board 0x5218; 6 moves played
    .byte 0x21, 0x52, 3 # board 0x5221; 6 moves played
    .byte 0x24, 0x52, 3 # board 0x5224; 6 moves played
    .byte 0x42, 0x52, 6 # board 0x5242; 6 moves played
    .byte 0x48, 0x52, 6 # board 0x5248; 6 moves played
    .byte 0x60, 0x52, 6 # board 0x5260; 6 moves played
    .byte 0x06, 0x58, 2 # board 0x5806; 6 moves played
    .byte 0x09, 0x58, 2 # board 0x5809; 6 moves played
    .byte 0x12, 0x58, 3 # board 0x5812; 6 moves played
    .byte 0x18, 0x58, 5 # board 0x5818; 6 moves played
    .byte 0x42, 0x58, 2 # board 0x5842; 6 moves played
    .byte 0x48, 0x58, 2 # board 0x5848; 6 moves played
    .byte 0x81, 0x58, 1 # board 0x5881; 6 moves played
    .byte 0x84, 0x58, 0 # board 0x5884; 6 moves played
    .byte 0x90, 0x58, 0 # board 0x5890; 6 moves played
    .byte 0x02, 0x59, 2 # board 0x5902; 6 moves played
    .byte 0x08, 0x59, 2 # board 0x5908; 6 moves played
    .byte 0x80, 0x59, 0 # board 0x5980; 6 moves played
    .byte 0x01, 0x5a, 1 # board 0x5a01; 6 moves played
    .byte 0x04, 0x5a, 0 # board 0x5a04; 6 moves played
    .byte 0x10, 0x5a, 3 # board 0x5a10; 6 moves played
    .byte 0x40, 0x5a, 2 # board 0x5a40; 6 moves played
    .byte 0x16, 0x60, 5 # board 0x6016; 6 moves played
    .byte 0x25, 0x60, 3 # board 0x6025; 6 moves played
    .byte 0x46, 0x60, 2 # board 0x6046; 6 moves played
    .byte 0x52, 0x60, 1 # board 0x6052; 6 moves played
    .byte 0x61, 0x60, 1 # board 0x6061; 6 moves played
    .byte 0x64, 0x60, 6 # board 0x6064; 6 moves played
    .byte 0x85, 0x60, 2 # board 0x6085; 6 moves played
    .byte 0x91, 0x60, 1 # board 0x6091; 6 moves played
    .byte 0x94, 0x60, 5 # board 0x6094; 6 moves played
    .byte 0x06, 0x61, 2 # board 0x6106; 6 moves played
    .byte 0x21, 0x61, 1 # board 0x6121; 6 moves played
    .byte 0x24, 0x61, 6 # board 0x6124; 6 moves played
    .byte 0x42, 0x61, 1 # board 0x6142; 6 moves played
    .byte 0x60, 0x61, 0 # board 0x6160; 6 moves played
    .byte 0x81, 0x61, 1 # board 0x6181; 6 moves played
    .byte 0x84, 0x61, 2 # board 0x6184; 6 moves played
    .byte 0x05, 0x62, 2 # board 0x6205; 6 moves played
    .byte 0x11, 0x62, 1 # board 0x6211; 6 moves played
    .byte 0x14, 0x62, 3 # board 0x6214; 6 moves played
    .byte 0x41, 0x62, 1 # board 0x6241; 6 moves played
    .byte 0x44, 0x62, 0 # board 0x6244; 6 moves played
    .byte 0x50, 0x62, 1 # board 0x6250; 6 moves played
    .byte 0x06, 0x64, 2 # board 0x6406; 6 moves played
    .byte 0x12, 0x64, 1 # board 0x6412; 6 moves played
    .byte 0x21, 0x64, 1 # board 0x6421; 6 moves played
    .byte 0x24, 0x64, 0 # board 0x6424; 6 moves played
    .byte 0x42, 0x64, 1 # board 0x6442; 6 moves played
    .byte 0x60, 0x64, 1 # board 0x6460; 6 moves played
    .byte 0x81, 0x64, 1 # board 0x6481; 6 moves played
    .byte 0x84, 0x64, 5 # board 0x6484; 6 moves played
    .byte 0x90, 0x64, 1 # board 0x6490; 6 moves played
    .byte 0x02, 0x65, 1 # board 0x6502; 6 moves played
    .byte 0x20, 0x65, 1 # board 0x6520; 6 moves played
    .byte 0x80, 0x65, 1 # board 0x6580; 6 moves played
    .byte 0x01, 0x66, 1 # board 0x6601; 6 moves played
    .byte 0x04, 0x66, 3 # board 0x6604; 6 moves played
    .byte 0x10, 0x66, 0 # board 0x6610; 6 moves played
    .byte 0x40, 0x66, 1 # board 0x6640; 6 moves played
    .byte 0x05, 0x68, 2 # board 0x6805; 6 moves played
    .byte 0x11, 0x68, 1 # board 0x6811; 6 moves played
    .byte 0x14, 0x68, 0 # board 0x6814; 6 moves played
    .byte 0x41, 0x68, 1 # board 0x6841; 6 moves played
    .byte 0x44, 0x68, 2 # board 0x6844; 6 moves played
    .byte 0x50, 0x68, 1 # board 0x6850; 6 moves played
    .byte 0x01, 0x69, 1 # board 0x6901; 6 moves played
    .byte 0x04, 0x69, 2 # board 0x6904; 6 moves played
    .byte 0x40, 0x69, 1 # board 0x6940; 6 moves played
    .byte 0x59, 0x80, 7 # board 0x8059; 6 moves played
    .byte 0x65, 0x80, 5 # board 0x8065; 6 moves played
    .byte 0x19, 0x81, 7 # board 0x8119; 6 moves played
    .byte 0x25, 0x81, 6 # board 0x8125; 6 moves played
    .byte 0x49, 0x81, 6 # board 0x8149; 6 moves played
    .byte 0x58, 0x81, 0 # board 0x8158; 6 moves played
    .byte 0x61, 0x81, 6 # board 0x8161; 6 moves played
    .byte 0x64, 0x81, 0 # board 0x8164; 6 moves played
    .byte 0x85, 0x81, 2 # board 0x8185; 6 moves played
    .byte 0x91, 0x81, 1 # board 0x8191; 6 moves played
    .byte 0x94, 0x81, 0 # board 0x8194; 6 moves played
    .byte 0x45, 0x82, 2 # board 0x8245; 6 moves played
    .byte 0x51, 0x82, 1 # board 0x8251; 6 moves played
    .byte 0x54, 0x82, 0 # board 0x8254; 6 moves played
    .byte 0x19, 0x84, 3 # board 0x8419; 6 moves played
    .byte 0x25, 0x84, 5 # board 0x8425; 6 moves played
    .byte 0x58, 0x84, 0 # board 0x8458; 6 moves played
    .byte 0x64, 0x84, 0 # board 0x8464; 6 moves played
    .byte 0x85, 0x84, 5 # board 0x8485; 6 moves played
    .byte 0x91, 0x84, 1 # board 0x8491; 6 moves played
    .byte 0x94, 0x84, 0 # board 0x8494; 6 moves played
    .byte 0x09, 0x85, 7 # board 0x8509; 6 moves played
    .byte 0x18, 0x85, 0 # board 0x8518; 6 moves played
    .byte 0x21, 0x85, 3 # board 0x8521; 6 moves played
    .byte 0x24, 0x85, 0 # board 0x8524; 6 moves played
    .byte 0x48, 0x85, 0 # board 0x8548; 6 moves played
    .byte 0x60, 0x85, 0 # board 0x8560; 6 moves played
    .byte 0x81, 0x85, 1 # board 0x8581; 6 moves played
    .byte 0x84, 0x85, 0 # board 0x8584; 6 moves played
    .byte 0x90, 0x85, 0 # board 0x8590; 6 moves played
    .byte 0x05, 0x86, 2 # board 0x8605; 6 moves played
    .byte 0x11, 0x86, 3 # board 0x8611; 6 moves played
    .byte 0x14, 0x86, 0 # board 0x8614; 6 moves played
    .byte 0x44, 0x86, 0 # board 0x8644; 6 moves played
    .byte 0x50, 0x86, 0 # board 0x8650; 6 moves played
    .byte 0x45, 0x88, 2 # board 0x8845; 6 moves played
    .byte 0x51, 0x88, 7 # board 0x8851; 6 moves played
    .byte 0x54, 0x88, 0 # board 0x8854; 6 moves played
    .byte 0x05, 0x89, 2 # board 0x8905; 6 moves played
    .byte 0x11, 0x89, 7 # board 0x8911; 6 moves played
    .byte 0x14, 0x89, 0 # board 0x8914; 6 moves played
    .byte 0x41, 0x89, 1 # board 0x8941; 6 moves played
    .byte 0x44, 0x89, 0 # board 0x8944; 6 moves played
    .byte 0x50, 0x89, 0 # board 0x8950; 6 moves played
    .byte 0x19, 0x90, 3 # board 0x9019; 6 moves played
    .byte 0x25, 0x90, 3 # board 0x9025; 6 moves played
    .byte 0x49, 0x90, 6 # board 0x9049; 6 moves played
    .byte 0x58, 0x90, 0 # board 0x9058; 6 moves played
    .byte 0x61, 0x90, 5 # board 0x9061; 6 moves played
    .byte 0x64, 0x90, 0 # board 0x9064; 6 moves played
    .byte 0x85, 0x90, 2 # board 0x9085; 6 moves played
    .byte 0x91, 0x90, 5 # board 0x9091; 6 moves played
    .byte 0x94, 0x90, 0 # board 0x9094; 6 moves played
    .byte 0x09, 0x91, 2 # board 0x9109; 6 moves played
    .byte 0x18, 0x91, 0 # board 0x9118; 6 moves played
    .byte 0x21, 0x91, 6 # board 0x9121; 6 moves played
    .byte 0x24, 0x91, 0 # board 0x9124; 6 moves played
    .byte 0x48, 0x91, 0 # board 0x9148; 6 moves played
    .byte 0x60, 0x91, 0 # board 0x9160; 6 moves played
    .byte 0x81, 0x91, 1 # board 0x9181; 6 moves played
    .byte 0x84, 0x91, 0 # board 0x9184; 6 moves played
    .byte 0x90, 0x91, 0 # board 0x9190; 6 moves played
    .byte 0x05, 0x92, 2 # board 0x9205; 6 moves played
    .byte 0x11, 0x92, 3 # board 0x9211; 6 moves played
    .byte 0x14, 0x92, 0 # board 0x9214; 6 moves played
    .byte 0x41, 0x92, 2 # board 0x9241; 6 moves played
    .byte 0x44, 0x92, 0 # board 0x9244; 6 moves played
    .byte 0x50, 0x92, 0 # board 0x9250; 6 moves played
    .byte 0x09, 0x94, 3 # board 0x9409; 6 moves played
    .byte 0x18, 0x94, 0 # board 0x9418; 6 moves played
    .byte 0x21, 0x94, 5 # board 0x9421; 6 moves played
    .byte 0x24, 0x94, 0 # board 0x9424; 6 moves played
    .byte 0x48, 0x94, 0 # board 0x9448; 6 moves played
    .byte 0x60, 0x94, 0 # board 0x9460; 6 moves played
    .byte 0x81, 0x94, 5 # board 0x9481; 6 moves played
    .byte 0x84, 0x94, 0 # board 0x9484; 6 moves played
    .byte 0x90, 0x94, 0 # board 0x9490; 6 moves played
    .byte 0x08, 0x95, 0 # board 0x9508; 6 moves played
    .byte 0x20, 0x95, 0 # board 0x9520; 6 moves played
    .byte 0x80, 0x95, 0 # board 0x9580; 6 moves played
    .byte 0x01, 0x96, 2 # board 0x9601; 6 moves played
    .byte 0x04, 0x96, 0 # board 0x9604; 6 moves played
    .byte 0x10, 0x96, 0 # board 0x9610; 6 moves played
    .byte 0x40, 0x96, 0 # board 0x9640; 6 moves played
    .byte 0x05, 0x98, 2 # board 0x9805; 6 moves played
    .byte 0x11, 0x98, 1 # board 0x9811; 6 moves played
    .byte 0x14, 0x98, 0 # board 0x9814; 6 moves played
    .byte 0x41, 0x98, 2 # board 0x9841; 6 moves played
    .byte 0x44, 0x98, 0 # board 0x9844; 6 moves played
    .byte 0x50, 0x98, 0 # board 0x9850; 6 moves played
    .byte 0x01, 0x99, 2 # board 0x9901; 6 moves played
    .byte 0x04, 0x99, 0 # board 0x9904; 6 moves played
    .byte 0x10, 0x99, 0 # board 0x9910; 6 moves played
    .byte 0x40, 0x99, 0 # board 0x9940; 6 moves played
    .byte 0x45, 0xa0, 6 # board 0xa045; 6 moves played
    .byte 0x51, 0xa0, 1 # board 0xa051; 6 moves played
    .byte 0x54, 0xa0, 0 # board 0xa054; 6 moves played
    .byte 0x05, 0xa1, 6 # board 0xa105; 6 moves played
    .byte 0x11, 0xa1, 1 # board 0xa111; 6 moves played
    .byte 0x14, 0xa1, 0 # board 0xa114; 6 moves played
    .byte 0x41, 0xa1, 1 # board 0xa141; 6 moves played
    .byte 0x44, 0xa1, 0 # board 0xa144; 6 moves played
    .byte 0x50, 0xa1, 0 # board 0xa150; 6 moves played
    .byte 0x05, 0xa4, 2 # board 0xa405; 6 moves played
    .byte 0x11, 0xa4, 1 # board 0xa411; 6 moves played
    .byte 0x14, 0xa4, 0 # board 0xa414; 6 moves played
    .byte 0x44, 0xa4, 0 # board 0xa444; 6 moves played
    .byte 0x50, 0xa4, 0 # board 0xa450; 6 moves played
    .byte 0x01, 0xa5, 1 # board 0xa501; 6 moves played
    .byte 0x04, 0xa5, 0 # board 0xa504; 6 moves played
    .byte 0x10, 0xa5, 0 # board 0xa510; 6 moves played
    .byte 0x40, 0xa5, 0 # board 0xa540; 6 moves played
    .byte 0x9a, 0x15, 8 # board 0x159a; 8 moves played
    .byte 0xa6, 0x15, 8 # board 0x15a6; 8 moves played
    .byte 0xa9, 0x15, 8 # board 0x15a9; 8 moves played
    .byte 0x5a, 0x16, 8 # board 0x165a; 8 moves played
    .byte 0x66, 0x16, 8 # board 0x1666; 8 moves played
    .byte 0x5a, 0x19, 8 # board 0x195a; 8 moves played
    .byte 0x99, 0x19, 8 # board 0x1999; 8 moves played
    .byte 0x56, 0x1a, 8 # board 0x1a56; 8 moves played
    .byte 0x59, 0x1a, 8 # board 0x1a59; 8 moves played
    .byte 0x66, 0x25, 8 # board 0x2566; 8 moves played
    .byte 0x96, 0x25, 8 # board 0x2596; 8 moves played
    .byte 0xa5, 0x25, 8 # board 0x25a5; 8 moves played
    .byte 0x56, 0x26, 8 # board 0x2656; 8 moves played
    .byte 0x56, 0x29, 8 # board 0x2956; 8 moves played
    .byte 0xa6, 0x45, 7 # board 0x45a6; 8 moves played
    .byte 0xa9, 0x45, 7 # board 0x45a9; 8 moves played
    .byte 0x5a, 0x46, 7 # board 0x465a; 8 moves played
    .byte 0x66, 0x46, 7 # board 0x4666; 8 moves played
    .byte 0x56, 0x4a, 7 # board 0x4a56; 8 moves played
    .byte 0x59, 0x4a, 7 # board 0x4a59; 8 moves played
    .byte 0xa6, 0x51, 6 # board 0x51a6; 8 moves played
    .byte 0xa9, 0x51, 6 # board 0x51a9; 8 moves played
    .byte 0x5a, 0x52, 6 # board 0x525a; 8 moves played
    .byte 0x66, 0x52, 6 # board 0x5266; 8 moves played
    .byte 0x69, 0x52, 6 # board 0x5269; 8 moves played
    .byte 0x5a, 0x58, 5 # board 0x585a; 8 moves played
    .byte 0x99, 0x58, 5 # board 0x5899; 8 moves played
    .byte 0x4a, 0x59, 2 # board 0x594a; 8 moves played
    .byte 0x89, 0x59, 2 # board 0x5989; 8 moves played
    .byte 0x16, 0x5a, 3 # board 0x5a16; 8 moves played
    .byte 0x19, 0x5a, 3 # board 0x5a19; 8 moves played
    .byte 0x46, 0x5a, 2 # board 0x5a46; 8 moves played
    .byte 0x49, 0x5a, 2 # board 0x5a49; 8 moves played
    .byte 0x52, 0x5a, 1 # board 0x5a52; 8 moves played
    .byte 0x58, 0x5a, 0 # board 0x5a58; 8 moves played
    .byte 0x66, 0x61, 6 # board 0x6166; 8 moves played
    .byte 0xa5, 0x61, 6 # board 0x61a5; 8 moves played
    .byte 0x56, 0x62, 6 # board 0x6256; 8 moves played
    .byte 0x65, 0x62, 6 # board 0x6265; 8 moves played
    .byte 0x66, 0x64, 5 # board 0x6466; 8 moves played
    .byte 0x96, 0x64, 5 # board 0x6496; 8 moves played
    .byte 0xa5, 0x64, 5 # board 0x64a5; 8 moves played
    .byte 0x26, 0x65, 3 # board 0x6526; 8 moves played
    .byte 0x62, 0x65, 1 # board 0x6562; 8 moves played
    .byte 0x86, 0x65, 2 # board 0x6586; 8 moves played
    .byte 0xa1, 0x65, 1 # board 0x65a1; 8 moves played
    .byte 0xa4, 0x65, 0 # board 0x65a4; 8 moves played
    .byte 0x16, 0x66, 3 # board 0x6616; 8 moves played
    .byte 0x25, 0x66, 3 # board 0x6625; 8 moves played
    .byte 0x46, 0x66, 2 # board 0x6646; 8 moves played
    .byte 0x52, 0x66, 1 # board 0x6652; 8 moves played
    .byte 0x64, 0x66, 0 # board 0x6664; 8 moves played
    .byte 0x56, 0x68, 5 # board 0x6856; 8 moves played
    .byte 0x46, 0x69, 2 # board 0x6946; 8 moves played
    .byte 0x85, 0x69, 2 # board 0x6985; 8 moves played
    .byte 0x45, 0x6a, 2 # board 0x6a45; 8 moves played
    .byte 0x51, 0x6a, 1 # board 0x6a51; 8 moves played
    .byte 0x54, 0x6a, 0 # board 0x6a54; 8 moves played
    .byte 0x99, 0x85, 7 # board 0x8599; 8 moves played
    .byte 0xa5, 0x85, 7 # board 0x85a5; 8 moves played
    .byte 0x59, 0x89, 7 # board 0x8959; 8 moves played
    .byte 0x69, 0x91, 6 # board 0x9169; 8 moves played
    .byte 0x99, 0x91, 6 # board 0x9199; 8 moves played
    .byte 0xa5, 0x91, 6 # board 0x91a5; 8 moves played
    .byte 0x59, 0x92, 6 # board 0x9259; 8 moves played
    .byte 0x99, 0x94, 5 # board 0x9499; 8 moves played
    .byte 0xa5, 0x94, 5 # board 0x94a5; 8 moves played
    .byte 0x29, 0x95, 3 # board 0x9529; 8 moves played
    .byte 0x68, 0x95, 0 # board 0x9568; 8 moves played
    .byte 0x89, 0x95, 2 # board 0x9589; 8 moves played
    .byte 0x98, 0x95, 0 # board 0x9598; 8 moves played
    .byte 0xa1, 0x95, 1 # board 0x95a1; 8 moves played
    .byte 0xa4, 0x95, 0 # board 0x95a4; 8 moves played
    .byte 0x19, 0x96, 3 # board 0x9619; 8 moves played
    .byte 0x58, 0x96, 0 # board 0x9658; 8 moves played
    .byte 0x59, 0x98, 5 # board 0x9859; 8 moves played
    .byte 0x19, 0x99, 3 # board 0x9919; 8 moves played
    .byte 0x49, 0x99, 2 # board 0x9949; 8 moves played
    .byte 0x58, 0x99, 0 # board 0x9958; 8 moves played
    .byte 0x85, 0x99, 2 # board 0x9985; 8 moves played
    .byte 0x91, 0x99, 1 # board 0x9991; 8 moves played
    .byte 0x94, 0x99, 0 # board 0x9994; 8 moves played
    .byte 0x45, 0x9a, 2 # board 0x9a45; 8 moves played
    .byte 0x51, 0x9a, 1 # board 0x9a51; 8 moves played
    .byte 0x54, 0x9a, 0 # board 0x9a54; 8 moves played
    .byte 0x65, 0xa1, 6 # board 0xa165; 8 moves played
    .byte 0x25, 0xa5, 3 # board 0xa525; 8 moves played
    .byte 0x64, 0xa5, 0 # board 0xa564; 8 moves played
    .byte 0x85, 0xa5, 2 # board 0xa585; 8 moves played
    .byte 0x91, 0xa5, 1 # board 0xa591; 8 moves played
    .byte 0x94, 0xa5, 0 # board 0xa594; 8 moves played
    .byte 0x54, 0xa6, 0 # board 0xa654; 8 moves played
lookup_table_end:

.text 0x00400000
start:
    lui s0, 0x10010
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lui s1, 0xffff0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lui sp, 0x10011
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s2, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 16
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 44(s1)            # RGB565; data write commits pixel
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
new_game:
    sh zero, 0(s0)           # Empty outer cells; AI centre is implicit
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sb t0, 2(s0)            # One move already played: AI at centre
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, -1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 16(s0)            # selected square
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw zero, 20(s0)          # result: 0 playing, 1 X, 2 O, 3 draw
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw zero, 128(s1)         # No timed AI response yet; opening move is fixed
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 16
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 4(s0)             # Only centre (square 4) occupied
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 96(s1)            # LED[8:0] mirrors occupied squares
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, render
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
poll:
    jal ra, readkeys
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    xori t0, s2, -1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    and s3, a0, t0           # new presses
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s2, a0, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    andi t0, s3, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t0, zero, new_game
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw t0, 100(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    andi t0, t0, 511
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a1, zero, -1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq t0, zero, selection_done
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, t0, -1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    and t1, t0, t1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t1, zero, selection_done
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a1, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
find_index:
    andi t1, t0, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t1, zero, selection_done
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    srli t0, t0, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a1, a1, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, find_index
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
selection_done:
    lw t0, 16(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq t0, a1, selection_same
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw a1, 16(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, render
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
selection_same:
    lw t0, 20(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t0, zero, poll
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    andi t0, s3, 2
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq t0, zero, poll
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw t0, 16(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    blt t0, zero, poll
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a0, t0, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, get_cell
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne a0, zero, poll
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw zero, 128(s1)         # Clear last timing; terminal human move leaves zero
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
ai_timer_start:
    lw s6, 160(s1)           # Valid human move accepted; helpers preserve s6
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw a0, 16(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a1, zero, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, put_cell
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    # Draw both moves together after timing, or draw the terminal human move.
    jal ra, outcome
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne a0, zero, game_over
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lhu a0, 0(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lbu a1, 2(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, lookup_move
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 9
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bgeu a1, t0, lookup_error
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s5, a1, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a0, a1, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, get_cell
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne a0, zero, lookup_error
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a0, s5, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a1, zero, 2
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, put_cell
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
show_ai_move:
ai_timer_stop:
    lw t0, 160(s1)          # AI reply has been chosen, validated and recorded
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sub t0, t0, s6          # Unsigned elapsed cycles, including counter wrap
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 128(s1)           # Hold latest response cycles at 0xFFFF0080 (hex)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
ai_move_shown:
    jal ra, outcome
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne a0, zero, game_over
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, render
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, poll
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
lookup_error:
    addi t0, zero, 4
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 20(s0)            # Stop accepting moves; reset remains active
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, poll
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
game_over:
    sw a0, 20(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, render
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, poll
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0

# Return PB[1:0] after it has stayed unchanged for 4096 CPU cycles.
# Tune t4's value to CPU_Hz * desired debounce seconds.
readkeys:
    lw t0, 104(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    andi t0, t0, 3
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw t1, 160(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lui t4, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
keys_wait:
    lw t2, 104(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    andi t2, t2, 3
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t0, t2, keys_changed
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw t3, 160(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sub t3, t3, t1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bltu t3, t4, keys_wait
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a0, t0, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jalr zero, 0(ra)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
keys_changed:
    addi t0, t2, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw t1, 160(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, keys_wait
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0

# Decode square a0 (0..8) from the 16-bit board. Return a0=0/1/2.
# Clobbers t4,t5 only. Centre (square 4) always returns AI (2).
get_cell:
    addi t4, zero, 4
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq a0, t4, cell_centre
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bltu a0, t4, cell_shift
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a0, a0, -1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
cell_shift:
    slli t4, a0, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lhu t5, 0(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    srl a0, t5, t4
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    andi a0, a0, 3
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jalr zero, 0(ra)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
cell_centre:
    addi a0, zero, 2
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jalr zero, 0(ra)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0

# Place a1=1/2 in empty non-centre square a0. Caller checks legality.
# Only sets bits; never clears/overwrites an occupied square.
put_cell:
    addi t3, zero, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sll t3, t3, a0           # LED bit uses original square index 0..8
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 4
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bltu a0, t0, put_shift
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a0, a0, -1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
put_shift:
    slli t0, a0, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    slli t1, a1, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sll t1, t1, t0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lhu t2, 0(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    or t2, t2, t1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sh t2, 0(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lbu t0, 2(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, t0, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sb t0, 2(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw t0, 4(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    or t0, t0, t3
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 4(s0)             # Keep all previous occupied-square LEDs on
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 96(s1)            # Write occupancy mask to 0xFFFF0060
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jalr zero, 0(ra)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0

# a0=16-bit board, a1=total moves already played (2,4,6,8).
# Return a1=move 0..8, or 255 when absent. No recursion or stack frame.
# Directory at DMEM+128: four {uint16 start_index, uint16 count} records.
# Table at DMEM+144: packed {uint16 board, uint8 move} records, NO padding.
# Odd entries have unaligned board fields: assemble keys from two LBU loads.
lookup_move:
    addi t0, a1, -2
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, zero, 7
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bgeu t0, t1, lookup_missing
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    andi t1, t0, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t1, zero, lookup_missing
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    slli t0, t0, 1           # group index * 4
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, s0, 128
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    add t0, t0, t1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lhu t1, 0(t0)            # first entry index for this move count
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lhu t2, 2(t0)            # number of entries in group
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    slli t3, t1, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    add t1, t1, t3          # first entry index * 3 bytes
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, s0, 144
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    add t0, t0, t1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
lookup_loop:
    beq t2, zero, lookup_missing
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lbu t1, 0(t0)            # board low byte; safe at every address
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lbu t3, 1(t0)            # board high byte
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    slli t3, t3, 8
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    or t1, t1, t3           # reconstruct unsigned 16-bit key
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq t1, a0, lookup_found
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, t0, 3           # next packed record; no padding byte
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t2, t2, -1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, lookup_loop
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
lookup_found:
    lbu a1, 2(t0)            # unsigned one-byte move
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jalr zero, 0(ra)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
lookup_missing:
    addi a1, zero, 255
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jalr zero, 0(ra)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0

# Return 0 playing, 1 X win, 2 O win, 3 draw.
outcome:
    addi sp, sp, -16
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw ra, 12(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, s0, 32
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, s0, 56
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
check_line:
    lbu a0, 0(t0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, get_cell
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t3, a0, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq a0, zero, next_line
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lbu a0, 1(t0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, get_cell
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne a0, t3, next_line
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lbu a0, 2(t0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, get_cell
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq a0, t3, outcome_return
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
next_line:
    addi t0, t0, 3
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bltu t0, t1, check_line
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lbu t0, 2(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, zero, 9
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq t0, t1, drawn
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a0, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, outcome_return
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
drawn:
    addi a0, zero, 3
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
outcome_return:
    lw ra, 12(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi sp, sp, 16
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jalr zero, 0(ra)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0

# Full 96x64 redraw. Nine 32x21 tiles, white grid, green selection.
# X blue, O pink; result changes grid to cyan (X), magenta (O), yellow(draw).
# Sprite rows are loaded with LHU; RGB565 pixels are sent with SH.
render:
    addi sp, sp, -32
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw ra, 28(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw s2, 24(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw s3, 20(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw s4, 16(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw s5, 12(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw s6, 8(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw s7, 4(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw s8, 0(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s2, zero, 0          # tile index
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s3, zero, 0          # tile origin x
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s4, zero, 0          # tile origin y
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
render_tile:
    addi a0, s2, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal ra, get_cell
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s5, a0, 0           # tile owner
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s6, zero, 0          # y within tile
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
render_row:
    addi s8, zero, 0          # glyph row mask
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, s6, -3
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, zero, 15
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bgeu t0, t1, glyph_ready
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq s5, zero, glyph_ready
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    slli t0, t0, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, s0, 64
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t2, zero, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq s5, t2, glyph_address
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, s0, 96
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
glyph_address:
    add t0, t0, t1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lhu s8, 0(t0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
glyph_ready:
    addi s7, zero, 0          # x within tile
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
render_pixel:
    addi a2, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw t0, 16(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t0, s2, pixel_background
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq s5, zero, selected_bg
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, pixel_background
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
selected_bg:
    addi a2, zero, 288        # dim green RGB565
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
pixel_background:
    addi t0, s7, -8
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, zero, 15
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bgeu t0, t1, pixel_grid
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    srl t0, s8, t0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    andi t0, t0, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq t0, zero, pixel_grid
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a2, zero, 31         # blue X
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq s5, t0, pixel_grid
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lui a2, 0x10
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a2, a2, -2017       # F81F magenta O
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
pixel_grid:
    addi t0, zero, 31
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq s7, t0, grid_colour
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 20
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne s6, t0, pixel_write
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
grid_colour:
    lui a2, 0x10
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a2, a2, -1          # FFFF white
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw t0, 20(s0)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    beq t0, zero, pixel_write
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, zero, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t0, t1, grid_ai
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lui a2, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a2, a2, -1          # 0FFF cyan-ish: human win
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, pixel_write
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
grid_ai:
    addi t1, zero, 2
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    bne t0, t1, grid_draw
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lui a2, 0x10
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a2, a2, -2017
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jal zero, pixel_write
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
grid_draw:
    lui a2, 0x10
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi a2, a2, -32         # FFE0 yellow
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
pixel_write:
    add t0, s3, s7
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 32(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    add t0, s4, s6
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 36(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sh a2, 40(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s7, s7, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 32
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    blt s7, t0, render_pixel
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s6, s6, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 21
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    blt s6, t0, render_row
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s2, s2, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s3, s3, 32
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 96
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    blt s3, t0, tile_next
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s3, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi s4, s4, 21
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
tile_next:
    addi t0, zero, 9
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    blt s2, t0, render_tile
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 63         # bottom screen row not covered by tiles
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sw t0, 36(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
bottom_row:
    sw t1, 32(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    sh zero, 40(s1)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t1, t1, 1
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi t0, zero, 96
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    blt t1, t0, bottom_row
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw s8, 0(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw s7, 4(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw s6, 8(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw s5, 12(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw s4, 16(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw s3, 20(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw s2, 24(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    lw ra, 28(sp)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi sp, sp, 32
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    jalr zero, 0(ra)
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0
    addi zero, zero, 0

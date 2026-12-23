/// The puzzles of the mock. `check_puzzles.dart` verifies them.
library;

/// Mates composed at random, with only one solution: id, position, solution.
const composedPuzzles = [
  ('S81VP', '4l1k2/8g/5+B3/9/3P5/9/9/9/9 b R 1', 'R*2a'),
  ('7Hb1D', '6gp1/7k1/5B3/3p5/4n+B1N1/9/9/9/9 b G 1', 'G*1b'),
  ('X8pPd', '3ls2kS/9/9/9/3P1p3/9/9/9/9 b G 1', 'G*2b'),
  ('5khxE', '7kp/4p4/4P2B1/3s5/5n1+B1/9/9/9/9 b G 1', 'G*3b'),
  ('3pyIg', '6pS1/4Bk3/7g1/5p3/9/9/9/9/9 b BG 1', 'G*4c 4b5a B*7c'),
  ('Arl63', '6plp/8k/9/6G2/3L4s/9/9/9/9 b RG 1', 'R*1d 1b2b G*2c'),
  ('iia3a', '9/4p3k/9/6+P1N/8p/9/9/9/9 b G 1', 'G*2c 1b1a 2c2b'),
  ('nXn9k', '4n2s1/6k2/5P3/6G2/7p1/9/9/9/9 b S 1', 'S*3c 3b3a 4c4b+'),
  ('3ksu9', '5k3/3G1l3/4ps2B/6S2/9/9/9/9/9 b SN 1', 'N*3c 4a3b S*2a'),
  ('mI4RO', '7k1/5p3/3S1G3/9/3n4p/9/9/9/9 b RG 1', 'R*2c 2a1a G*2b'),
  ('nl89S', '5k3/3G5/7p1/4Bp2R/6g1p/9/9/9/9 b S 1', 'S*3b 4a4b 5d4c+'),
  ('m995y', '5k1S1/5p2S/4g4/9/6Ns1/9/9/9/9 b RG 1', 'R*6a 4a5b G*5a'),
  ('7jqev', '8k/3lp4/8s/5p2L/8+B/9/9/9/9 b G 1', '1e3c 1a2a G*3b 2a1b 3b2b'),
  ('t0MLa', '7k1/9/3L1+Rl2/3N5/4p2n1/9/9/9/9 b BG 1', 'B*3b 2a1a 4c4a 1a1b G*2c'),
  ('tw0tE', '6l2/7k1/3G3Bp/5p1G1/7g1/9/9/9/9 b SN 1', 'N*1d 1c1d S*1c 2b1a 1c1b+'),
  ('Tldq8', '6s2/6k2/3l4S/9/4+R4/9/9/9/9 b BS 1', 'B*1d 3b4b S*5c 4b5a 5c5b+'),
  ('b8Vw2', '6p2/5Sk2/5n3/6l1p/3+R5/9/9/9/9 b G 1', 'G*3c 3b2a 6e2e 2a1a 3c2b'),
  ('xyL1a', '8k/6S2/7s1/8p/5lNp1/9/9/9/9 b S 1', 'S*2b 1a2b 3e2c+ 2b1a S*1b'),
];

/// Games between two engines that end with a mate, their moves separated by spaces or line breaks.
/// The puzzles below come from them.
const sourceGames = [
  '''
7g7f 3c3d 6i6h 4a3b 8h2b 3b2b 2h5h B*5d 4i3h 2b3c B*8f 8b5b 6h7g 3a3b 1g1f 5a4a 7g6f 7a7b 8i7g
6c6d 1f1e 4a3a 3i2h 6a5a 3g3f 5a4a 8f7e 5d3f 7e6d 3c4d 2h3g 4d5d 6d8f 3d3e 5g5f 5b6b 1e1d 1c1d
P*1c 8c8d 5h4h 3a2b 1c1b 3b3c 3g3f 3e3f B*2e P*6e 1b1a+ 2b1a 7g6e S*5g 2e4c+ 5g4h 3h4h 6b4b L*1c
1a2b 6e5c+ R*3i 4h4i 3i4i+ 5i4i P*4h 4i3i 4h4i+ 3i4i 5d5c 8f5c 2b3a S*1b P*4h 4i4h 3f3g+ 4h5i
G*5h 5i5h 3g4g 5h4g N*3e 4g3f P*3b 1b2a+ 3a2a R*1a 2a2b G*2a
''',
  '''
7g7f 4a3b 2h5h 9c9d 8h6f 1c1d 4g4f 3a4b 3i3h 5a4a 5g5f 6c6d 6f7g 8b5b 4i4h 4a3a 4h4g 7a7b 5i4h
5b6b 4f4e 9d9e 7i6h 6a5b 4h3i 3c3d 5h4h 2a3c 6i5i 7b6c 4g4f 6d6e 1g1f 6b6a 3h4g 6c5d 1f1e 6e6f
6g6f 3c4e 5i5h 1d1e P*1c 1a1c 4g3f 4c4d 4f4g 3a2a 8g8f P*6e 6h6g 7c7d 3f2e 5d4c 4g4f 9a9c 6f6e
P*6d P*1d 9e9f 4f4e 3b3c 1i1e P*1b 1d1c+ 1b1c 4h1h 2b3a 4e4f 9f9g+ 1e1c P*1d 1h1d 2a3b 1c1a+
9g8g 7g6f 6d6e 1d1b+ 3b4a 6f5e 6e6f 6g6f 9c9i+ L*6d P*6c 6d6c 6a6c P*6d 6c7c 1a2a 4c3b 8i7g 3b2a
1b2a 8g7g N*6e 7c7b 6d6c+ 5b6c 5e9a+ 7g6h 5h6h 8a9c S*6d 6c6b 6e7c+ L*5a P*6c L*4e 3i2h 6b6a
P*4c 3c4c 7c7b 6a7b 9a8a P*6g 8a7b N*1f 2e1f N*3b G*2b 4c3c 6d5c 5a5c 7b6b S*5a 2b3a 4b3a B*5b
4a4b R*4a
''',
  '''
7g7f 3c3d 2h6h 9c9d 3i4h 3d3e 6i5h 4a4b 8h2b 3a2b B*6f 2b3c 6f7g B*2h 1i1h 2h1i+ 2g2f 1i2i 7i8h
2i1h 9g9f 1h5d 4i3i 3c4d 4g4f 4b3c 4h4g L*1e 9f9e 5d7f 3i2h 1e1g 9e9d 9a9d 9i9d 7f9d L*9h 9d8d
7g6f 8d7d 6h7h L*6d 6f4d 6d6g+ 4d3c+ 2a3c 5h6g P*9g L*4i 7d8d 8h9g B*3d S*5f N*6e 4g5h 3e3f 9g8h
6c6d P*6f 8b6b 6f6e 1g1h+ 2h1h P*9g L*6c 6b6c G*7e 8d9e 8h7g 3d5f 7e6d 9e7g 7h7g 6c6b 5g5f 6a5b
B*9f P*6c B*2b S*4b N*9c 7a7b 2b1a+ 9g9h+ 1a2b 9h8i 9c8a+ 6c6d 8a7a L*7d 9f7d 7c7d 7a7b 6b7b
1h2h N*8e 7g7f 3f3g+ P*7c S*4h 4i4h N*4g 5h4g 3g4h 5i4h 7b9b S*9f 7d7e 7f8f 3c2e L*9e L*9d S*8a
9b9a 7c7b+ L*3c 4h5i 2e3g+ 2h3h 3g3h P*9b 9a8a 4g3h 3c3h+ 7b8a G*4h 5i6h B*5i 6h5g 5i8f 8g8f
R*3g 5g6h S*7i 6h7h G*8h 7h6i S*7h
''',
  '''
7g7f 3c3d 4g4f 2b8h 7i8h B*5d B*6f 3a2b 6i7h 8b6b 5i6i 6c6d 7h7g 5d6e 4i5h 6e5d 3i3h 7a7b 6i7h
3d3e 1g1f 6a7a 5g5f 5d6c 5f5e 1c1d 7h7i 1a1b 3h4g 2c2d 5h5g 5a4b 5e5d 4a3b 6f2b+ 3b2b S*1a 2b3b
1i1g 6c5d 4f4e B*3i 2h5h 5d4e 1f1e 4b5b 4g3h 3i2h 1e1d 2a3c P*4f 4e5d 9g9f 3c2e 1d1c+ 5b6a 1g1d
2e1g 1c1b 3b4b L*5f 1g2i+ 1a2b 2h3i+ 5f5d 2i2h 5d5c+ 4b5c P*5d 5c6c 5d5c+ 6c5c 3h4g L*5e 4g5f
5e5f 5g5f S*4i 5h7h 3i2i 7g6f P*5h L*5e N*5d B*3d 6b4b 2b3c+ 4b4a 5e5d 2i5f 6f5f 7a6b 3d2c 4a5a
3c4b G*5b 4b5a 5b5a 2c4e+ 5c5d 4e5d 6a7a R*3a S*4b 3a2a+ 7b6c B*5c 7a8b 5c6b+ 5a6b 5d6c B*7a
6c6d P*6f N*7d 8b9b 2a7a 4i3h+ 7a8b
''',
  '''
7g7f 8b5b 6i6h 4a4b 2h4h 5c5d 9g9f 5d5e 4g4f 1c1d 4f4e 3c3d 7i7h 1d1e 4i5h 6a6b 9i9g 6c6d 3i3h
3a3b 5h4g 9c9d 3h4i 7a7b 4i3h 6b6c 9f9e 6c5d 4g4f 1e1f 9e9d 1f1g 2i1g 4c4d 8h6f 7b6c 9d9c+ P*1f
P*1b 9a9c 9g9c+ 5d6e 1b1a+ 2b1a P*1b 1a3c 1g2e 3c2b 9c8c 6c5d 6f9i 6e7f L*7g P*9h 9i8h 5d6e L*8b
5e5f 7g7f 5f5g+ 6h5g 5b5g G*5h 5g5b+ P*5f 3b4c 1b1a+ P*5g 5h6h 2a3c 4e4d 4c3b 6h5g P*5h 5g5h
2b1a 2e1c+ P*4e 4f5e P*5g 5h6h 4b5c 6h5g G*2h 1c1b 2h3h 4h3h S*2i 3h6h 5a4a 8b8a+ 1f1g 7f7c+
1g1h 1b1a 1h1i+ B*9f L*6c G*6b 9h9i+ 9f6c+ 5c6c 7c6c 5b6c 6b6c B*9e G*5b 4a3a 8i7g L*4a 1a1b
3b2a N*4c 4a4c R*4a 3a3b 4a2a+
''',
  '''
7g7f 3c3d 4g4f 4a3b 5g5f 8b5b 6i6h 5a4a 5f5e 5c5d 3g3f 5d5e 4i4h 6c6d 1g1f 3a4b 4h4g 7a7b 1f1e
4a3a 2i3g 2b3c 7f7e 6a5a 4f4e 3a2b 3g2e 8c8d 2h5h 2b3a 2e3c+ 2a3c B*2f N*7f 8h7g 3c4e 6h6i 4b5c
7g5e 4e3g+ 4g3g 4c4d 3g4g 7c7d N*4e P*5d 4e5c+ 5b5c 5e6d N*6a 2f4d 3a2a 4d5c+ 6a5c 6d5c+ B*4e
S*5f 4e5f 4g5f 5d5e B*4c S*6h 7i6h 3b4c R*3a 2a2b 5i4i 7f6h+ 5h6h 4c5c 3a5a+ B*3a 5a4a S*3b S*3c
2b3c 4a3a B*4b N*2e 3c4c 6h4h P*4d B*7f S*5d 3a7a 5e5f N*5e 4c5b G*6b
''',
  '''
7g7f 3c3d 5g5f 3d3e 5f5e 5c5d 2h5h 5d5e 8h5e P*5g 5h5g 2b5e 5g5e 8b5b B*5c B*2b 5e5g 3a4b 5c3e+
2b4d 3e4f 5b5g 4f5g 4d9i+ P*5b 5a6b 5i4h L*5c R*5i 5c5g 5i5g B*2d 5g5f R*5e L*5i 5e5b 7i6h P*5e
5f2f 6b7b 7f7e 7b8b 8i7g 9i8h 2f8f 8h9g 4h3h 7a7b P*5g 9g8f 8g8f 4b5c 6i5h 5b3b B*4e P*3d 3i4h
6c6d 3h2h 2a3c 4e3d 2d3e 3d2c R*2d 2c3d 2d3d P*9g 3e4d 4i3h 3c2e 8f8e 3d3c 2h3i 4a5b 3i4i 5b6c
8e8d 5c5d 8d8c+ 8b8c 4i3i 1c1d 1g1f 4d5c 9g9f 6d6e 2g2f 5c2f P*8d 8c8b 3i4i 3c3g 4h3g 2e3g 4i4h
P*3f R*2c B*4d 4h3i 3b2b 2c2b 4d2b R*4i 5e5f 8d8c+ 7b8c P*2d 2b3c 4g4f 5f5g 5h5g 8b7a P*5f S*2h
3i2h 3c7g 4i3i 7g6h+ S*2g 3g2i+ 3i2i S*3g 2h3i 6h5i N*4i 3g3h 2g3h 3f3g 3h4g R*3h 4g3h G*4h 3i2h
3g3h+ 2h2g 2f6b S*5c 6b5c P*3e 3h2i 2g3f 5i6i R*4g N*4d 3f2e R*2h 2e3d 4h4g 5g4g 6i4g 4i3g 5c4b
G*3c S*2e 3g2e 4g2e 3d2c 2e2d 2c3b G*3a
''',
];

/// Mates, and moves much better than all the others: id, index in [sourceGames], moves played before
/// the position to solve, solution.
const gamePuzzles = [
  ('99mhW', 0, 58, '6e5c+ 4b4c 5c4c'),
  ('p708D', 1, 130, 'B*5b 5a5b R*5a 4a4b 5a5b+'),
  ('wGw5H', 1, 132, 'R*4a'),
  ('VXZx3', 1, 94, '1b2a 8g7g 2e3d'),
  ('scB8f', 2, 135, 'G*8h 2b8h 8i8h 7h6i B*5h'),
  ('6jvr7', 2, 45, '2a3c 7h7d 7c7d'),
  ('MI7zc', 2, 102, '5h4g 3g4g 4h4g'),
  ('pVMw0', 3, 67, '4b5c 3h4g N*6e'),
  ('d6OcZ', 3, 71, '6c5c 3h4g L*5d'),
  ('Fv1ni', 4, 112, 'N*4c 4a4c R*4a 3a3b 4a2a+'),
  ('UK8iO', 4, 114, 'R*4a 3a3b 4a2a+'),
  ('5YAgk', 4, 86, '4h3h 6e7f 8b8a+'),
  ('Bxjd2', 5, 86, 'N*5e 4c5b G*6b'),
  ('AsjD7', 5, 88, 'G*6b'),
  ('N2kHD', 5, 46, '4e5c+ 5b5c 5e6d'),
  ('9FSUu', 6, 159, 'G*3a'),
];

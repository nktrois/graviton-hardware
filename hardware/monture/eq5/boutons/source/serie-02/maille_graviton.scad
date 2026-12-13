// Motif repris sans modification : hardware/focuser/mak150/focuser_mak150.scad
module trait(a, b, w) {
    hull() { translate(a) circle(d = w, $fn = 16); translate(b) circle(d = w, $fn = 16); }
}

module maille_cubique(a, type) {
    k = a * 0.42;
    f = [[0, 0], [a, 0], [a, a], [0, a]];
    b = [for (q = f) q + [k, k]];
    w = 0.6;
    atome = a * 0.24;
    translate([-(a + k) / 2, -(a + k) / 2]) {
        for (i = [0:3]) {
            trait(f[i], f[(i + 1) % 4], w);
            trait(b[i], b[(i + 1) % 4], w);
            trait(f[i], b[i], w);
        }
        for (q = concat(f, b)) translate(q) circle(d = atome, $fn = 24);
        c = [(a + k) / 2, (a + k) / 2];
        if (type == "cc") translate(c) circle(d = atome * 1.15, $fn = 24);
        if (type == "cfc")
            for (q = [[a / 2, a / 2], [a / 2 + k, a / 2 + k], [a / 2 + k / 2, k / 2], [a / 2 + k / 2, a + k / 2],
                      [k / 2, a / 2 + k / 2], [a + k / 2, a / 2 + k / 2]])
                translate(q) circle(d = atome * 0.85, $fn = 24);
    }
}

import std;

void main () {
    assert(f(10000, 1000000000000, 99824)[1] == 44353);
    assert(g(10000, 1000000000000, 99824) == 44353);
    assert(h(10000, 1000000000000, 99824) == 44353);
    assert(i(10000, 1000000000000, 99824) == 44353);
}

long pow (long a, long n, const long mod) {
    if (n == 0) {
        return 1 % mod;
    }
    if (n % 2 == 1) {
        return a * pow(a, n - 1, mod) % mod;
    }
    auto half = pow(a, n / 2, mod);
    return half * half % mod;
}

long[4] pow (long[4] a, long n, const long mod) {
    if (n == 0) {
        return [1 % mod, 0, 0, 1 % mod];
    }
    if (n % 2 == 1) {
        auto sm = pow(a, n - 1, mod);
        return [
            (a[0] * sm[0] + a[1] * sm[2]) % mod,
            (a[0] * sm[1] + a[1] * sm[3]) % mod,
            (a[2] * sm[0] + a[3] * sm[2]) % mod,
            (a[2] * sm[1] + a[3] * sm[3]) % mod
        ];
    }
    auto half = pow(a, n / 2, mod);
    return [
        (half[0] * half[0] + half[1] * half[2]) % mod,
        (half[0] * half[1] + half[1] * half[3]) % mod,
        (half[2] * half[0] + half[3] * half[2]) % mod,
        (half[2] * half[1] + half[3] * half[3]) % mod
    ];
}

long[2] f (long r, long n, const long mod) {
    if (n == 0) {
        return [1 % mod, 0];
    }
    if (n % 2 == 1) {
        auto ret = f(r, n - 1, mod);
        return [r * ret[0] % mod, (1 + r * ret[1]) % mod];
    }
    auto ret = f(r, n / 2, mod);
    return [ret[0] * ret[0] % mod, (ret[1] + ret[0] * ret[1] % mod) % mod];
}

long g (long r, long n, const long mod) {
    if (n == 0) {
        return 0;
    }
    if (n % 2 == 1) {
        return (1 + r * g(r, n - 1, mod)) % mod;
    }
    return (1 + r) * g(r * r % mod, n / 2, mod) % mod;
}

long h (long r, long n, const long mod) {
    if (r == 1) {
        return n % mod;
    }
    long ret = pow(r, n, mod * (r - 1)) - 1;
    if (ret < 0) {
        ret += mod * (r - 1);
    }
    ret /= r - 1;
    return ret;
}

long i (long r, long n, const long mod) {
    auto ret = pow([r, 1, 0, 1], n, mod);
    return ret[1];
}

import std;

void main () {
    assert(levelOne([0, 1, 2, 3, 4, 5], 3) == 3);
    assert(levelOne([0], 0) == 0);
    assert(levelOne([0, 1], 0) == 0);
    assert(levelOne([0, 1], 1) == 1);

    {
        auto A = [0, 1, 2, 3, 4, 5];
        assert(levelTwo(0, 5, (int p) => A[p] < 3) == 3);
    }
    assert(levelTwo(1, 998244353, (int p) => 1L * p * p < 998244353) == 31596);

    {
        auto A = [0, 1, 2, 3, 4, 5];
        assert(levelThree(ClosedIRange(0, 5), (int p) => A[p] < 3)[1].front() == 3);
    }
    assert(levelThree(ClosedIRange(1, 998244353), (int p) => 1L * p * p < 998244353)[1].front() == 31596);
    {
        auto A = [1, 3, 5, 10];
        assert(levelThree(ClosedIRange(0, 3), (int p) => A[p] <= 0) == [ClosedIRange.emptyRange(), ClosedIRange(0, 3)]);
    }

    writeln("all test passed");
}

int levelOne (int[] A, int x) {
    const int N = cast(int)(A.length);
    assert(0 < N);
    if (N == 1) {
        return 0;
    }

    int l = 0;
    int r = N - 1;

    while (1 < r - l) {
        int m = (l + r) / 2;
        if (A[m] < x) {
            l = m;
        }
        else {
            r = m;
        }
    }

    // A[l]かA[r]がxと等しい
    if (A[l] == x) {
        return l;
    }
    return r;
}

int levelTwo (int l, int r, bool delegate(int) f) {
    assert(l <= r);
    if (l == r) {
        return l;
    }
    assert(f(l) != f(r));

    while (1 < r - l) {
        int m = (l + r) / 2;
        if (f(m)) {
            l = m;
        }
        else {
            r = m;
        }
    }

    if (f(l)) {
        return r;
    }
    return l;
}

struct ClosedIRange {
    private int L, R;
    private bool emp = false;

    this (int L_, int R_) {
        enforce(L_ <= R_);
        L = L_;
        R = R_;
    }
    bool empty () {
        return emp;
    }
    static ClosedIRange emptyRange () {
        auto ret = ClosedIRange();
        ret.emp = true;
        return ret;
    }
    int front () {
        enforce(!empty());
        return L;
    }
    int back () {
        enforce(!empty());
        return R;
    }
}

ClosedIRange[2] levelThree (ClosedIRange R, bool delegate(int) f) {
    assert(!R.empty());
    int l = R.front();
    int r = R.back();

    if (f(l) == f(r)) {
        if (f(l)) {
            return [ClosedIRange(l, r), ClosedIRange.emptyRange()];
        }
        return [ClosedIRange.emptyRange(), ClosedIRange(l, r)];
    }

    while (1 < r - l) {
        int m = (l + r) / 2;
        if (f(m)) {
            l = m;
        }
        else {
            r = m;
        }
    }

    return [ClosedIRange(R.front(), l), ClosedIRange(r, R.back())];
}

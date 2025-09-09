import std.stdio;
import std.range;
import std.random;
import std.datetime;
import std.datetime.stopwatch;

void main () {
    immutable int seed = 42;
    Xorshift rnd;

    const int mMax = 20;
    auto sw = [StopWatch(AutoStart.no), StopWatch(AutoStart.no), StopWatch(AutoStart.no)];
    const auto f = [&randomSelect, &select, &sortSelect];
    const int N = 100000;

    auto ret = new Duration[][](3);

    foreach (mul; 1 .. mMax + 1) {
        const int M = mul * N;
        rnd.seed = seed;
        auto orig = new int[](M);
        auto copy = new int[](M);

        foreach (_; 0 .. 100) {
            // 配列生成
            foreach (i; 0 .. M) {
                orig[i] = rnd.front();
                rnd.popFront();
            }

            // 実行
            long v = -1;
            foreach (i; 0 .. 3) {
                copy[] = orig[];
                sw[i].start();
                int x = f[i](copy, M / 2);
                sw[i].stop();

                assert(v == -1 || v == x);
                v = x;
            }
        }

        // 書き込み + リセット
        foreach (i; 0 .. 3) {
            ret[i] ~= sw[i].peek();
            sw[i].reset();
        }
    }

    auto of = File("result", "w");
    of.writeln(mMax);

    foreach (i; 0 .. mMax) {
        foreach (j; 0 .. 3) {
            of.write(1. * ret[j][i].total!"usecs" / mMax, j == 2 ? "\n" : " ");
        }
    }
}

int sortSelect (int[] A, int k) {
    import std.exception: enforce;
    import std.algorithm: sort;
    enforce(0 <= k && k < A.length);

    sort(A);
    return A[k];
}

int select (int[] A, int k) {
    import std.exception: enforce;
    import std.algorithm: sort, min, swap;
    enforce(0 <= k && k < A.length);

    const int N = cast(int)(A.length);
    immutable int blockSize = 5;

    // 基底ケース
    if (N == 1) {
        return A[0];
    }

    // 小配列のソート
    int count = 0;
    while (blockSize * count < N) {
        int lower = blockSize * count;
        int upper = min(N, lower + blockSize);
        sort(A[lower .. upper]);
        swap(A[lower], A[lower + (upper - lower) / 2]);
        count++;
    }

    // 中央値を前に詰める
    foreach (i; 0 .. count) {
        swap(A[i], A[blockSize * i]);
    }

    // ピボット選択
    int piv = select(A[0 .. count], count / 2);

    // 集合の分割
    int loCount = 0;
    int hiCount = 0;
    foreach (i; 0 .. N) {
        if (A[i] < piv) {
            swap(A[i], A[loCount]);
            loCount++;
        }
    }
    foreach_reverse (i; 0 .. N) {
        if (piv < A[i]) {
            swap(A[i], A[N - hiCount - 1]);
            hiCount++;
        }
    }

    // 再帰的に呼び出し
    if (k + 1 <= loCount) {
        return select(A[0 .. loCount], k);
    }
    if (N - hiCount < k + 1) {
        return select(A[N - hiCount .. N], k - (N - hiCount));
    }
    return piv;
}

int randomSelect (int[] A, int k) {
    import std.exception: enforce;
    import std.algorithm: sort, min, swap;
    import std.random: uniform;
    enforce(0 <= k && k < A.length);

    const int N = cast(int)(A.length);

    // ピボットの選択
    int piv = A[uniform(0, N)];

    // 集合の分割
    int loCount = 0;
    int hiCount = 0;
    foreach (i; 0 .. N) {
        if (A[i] < piv) {
            swap(A[i], A[loCount]);
            loCount++;
        }
    }
    foreach_reverse (i; 0 .. N) {
        if (piv < A[i]) {
            swap(A[i], A[N - hiCount - 1]);
            hiCount++;
        }
    }

    // 再帰的に呼び出し
    if (k + 1 <= loCount) {
        return randomSelect(A[0 .. loCount], k);
    }
    if (N - hiCount < k + 1) {
        return randomSelect(A[N - hiCount .. N], k - (N - hiCount));
    }
    return piv;
}

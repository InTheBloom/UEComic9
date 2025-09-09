import std;

void main () {
    int N, Q;
    readf!"%d %d "(N, Q);
    string T = readln.chomp;

    TreapNode* tree = null;
    foreach (i; 0 .. N) {
        if (T[i] == '1') {
            tree = insert(tree, i);
        }
    }

    auto ans = new int[](0);
    foreach (i; 0 .. Q) {
        int c, k;
        readf!" %d %d"(c, k);
        if (c == 0) {
            tree = insert(tree, k);
        }
        if (c == 1) {
            tree = remove(tree, k);
        }
        if (c == 2) {
            auto mem = member(tree, k);
            ans ~= mem is null ? 0 : 1;
        }
        if (c == 3) {
            auto suc = succ(tree, k);
            ans ~= suc is null ? -1 : suc.val;
        }
        if (c == 4) {
            auto pre = pred(tree, k);
            ans ~= pre is null ? -1 : pre.val;
        }
    }

    // check all condition
    void f (TreapNode* r) {
        if (r is null) {
            return;
        }
        if (r.ch[0] !is null) {
            enforce(r.ch[0].val < r.val);
            enforce(r.pri < r.ch[0].pri);
            f(r.ch[0]);
        }
        if (r.ch[1] !is null) {
            enforce(r.val < r.ch[1].val);
            enforce(r.pri < r.ch[1].pri);
            f(r.ch[1]);
        }
    }
    f(tree);
    stderr.writeln("OK");

    writefln("%(%s\n%)", ans);
}

/* rotate
   o             o
  / \           / \
 ^   o   <=>   o   ^
    / \       / \
   ^   ^     ^   ^
*/

import std.random;
Xorshift rnd;
static this () {
    // 乱数エンジンの初期化
    rnd.seed = unpredictableSeed;
}

struct TreapNode {
    TreapNode*[2] ch;
    int val;
    uint pri;

    this (int v) {
        val = v;
        pri = rnd.front();
        rnd.popFront();
    }
}

TreapNode* rotL (TreapNode* r) {
    auto rch = r.ch[1];
    r.ch[1] = rch.ch[0];
    rch.ch[0] = r;
    return rch;
}

TreapNode* rotR (TreapNode* r) {
    auto lch = r.ch[0];
    r.ch[0] = lch.ch[1];
    lch.ch[1] = r;
    return lch;
}

TreapNode* insert (TreapNode* r, int v) {
    if (r is null) {
        return new TreapNode(v);
    }
    // 値の重複時は何もしない
    if (v == r.val) {
        return r;
    }
    if (v < r.val) {
        r.ch[0] = insert(r.ch[0], v);
        if (r.ch[0].pri < r.pri) {
            r = rotR(r);
        }
    }
    if (r.val < v) {
        r.ch[1] = insert(r.ch[1], v);
        if (r.ch[1].pri < r.pri) {
            r = rotL(r);
        }
    }
    return r;
}

TreapNode* remove (TreapNode* r, int v) {
    if (r is null) {
        return r;
    }
    if (r.val == v) {
        if (r.ch[0] !is null && r.ch[1] !is null) {
            if (r.ch[0].pri < r.ch[1].pri) {
                r = rotR(r);
                r.ch[1] = remove(r.ch[1], v);
            }
            else {
                r = rotL(r);
                r.ch[0] = remove(r.ch[0], v);
            }
            return r;
        }
        if (r.ch[0] !is null) {
            r = rotR(r);
            r.ch[1] = remove(r.ch[1], v);
            return r;
        }
        if (r.ch[1] !is null) {
            r = rotL(r);
            r.ch[0] = remove(r.ch[0], v);
            return r;
        }

        return null;
    }

    if (r.val < v) {
        r.ch[1] = remove(r.ch[1], v);
        return r;
    }
    r.ch[0] = remove(r.ch[0], v);
    return r;
}

TreapNode* member (TreapNode* r, int v) {
    while (r !is null) {
        if (r.val < v) {
            r = r.ch[1];
            continue;
        }
        if (v < r.val) {
            r = r.ch[0];
            continue;
        }
        return r;
    }
    return null;
}

TreapNode* pred (TreapNode* r, int v) {
    TreapNode* ret = null;
    while (r !is null) {
        if (r.val <= v) {
            if (ret is null || ret.val <= r.val) {
                ret = r;
            }
            r = r.ch[1];
            continue;
        }
        r = r.ch[0];
    }
    return ret;
}

TreapNode* succ (TreapNode* r, int v) {
    TreapNode* ret = null;
    while (r !is null) {
        if (v <= r.val) {
            if (ret is null || r.val <= ret.val) {
                ret = r;
            }
            r = r.ch[0];
            continue;
        }
        r = r.ch[1];
    }
    return ret;
}

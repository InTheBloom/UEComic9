import std;

void main () {
    // 図3.6のグラフを作成
    Node* root = new Node(null, null, 4);
    root.lch = new Node(null, null, 2);
    root.lch.lch = new Node(null, null, 1);
    root.lch.rch = new Node(null, null, 3);
    root.rch = new Node(null, null, 8);
    root.rch.rch = new Node(null, null, 9);
    root.rch.lch = new Node(null, null, 6);
    root.rch.lch.lch = new Node(null, null, 5);
    root.rch.lch.rch = new Node(null, null, 7);

    // pred
    writeln(" -- pred -- ");
    auto ret = pred(root, 10);
    writeln(ret is null ? "nullptr" : format("%s", *ret));
    writeln();

    // insert + remove
    writeln(" -- insert + remove -- ");
    f(root);
    root = insert(root, 11);
    f(root);
    root = remove1(root, 4);
    f(root);
    root = remove2(root, 7);
    f(root);
    writeln();

    // merge
    writeln(" -- merge -- ");
    Node* bigger = null;
    bigger = insert(bigger, 17);
    bigger = insert(bigger, 13);
    bigger = insert(bigger, 16);
    bigger = insert(bigger, 19);

    f(bigger);
    root = merge(root, bigger);
    f(root);
    writeln();

    writeln(" -- split -- ");
    // split
    auto sp1 = split(root, 7);
    f(sp1[0]);
    f(sp1[1]);
    auto sp2 = split(sp1[0], 0);
    f(sp2[0]);
    f(sp2[1]);
    auto sp3 = split(sp1[1], 15);
    f(sp3[0]);
    f(sp3[1]);

    // bstSort
    const int size = 200000;
    auto A = iota(size).array;
    randomShuffle(A);
    bstSort(A);
    foreach (i; 0 .. size) {
        assert(A[i] == i);
    }
}

void f (Node* r) {
    // 二分探索木条件のチェック
    void g (Node* cur) {
        if (cur is null) {
            return;
        }
        assert(cur.lch is null || cur.lch.val <= cur.val);
        assert(cur.rch is null || cur.val <= cur.rch.val);
        g(cur.lch);
        g(cur.rch);
    }
    g(r);

    // 小さい方から列挙
    int[] arr;
    void h (Node* cur) {
        if (cur is null) {
            return;
        }
        h(cur.lch);
        arr ~= cur.val;
        h(cur.rch);
    }
    h(r);
    writeln(arr);
    return;
}

void bstSort (int[] A) {
    Node* root = null;
    // Aをシャッフル -> 挿入
    randomShuffle(A);
    foreach (v; A) {
        root = insert(root, v);
    }

    // 行きがけ順で走査
    void f (Node* cur, ref int i) {
        if (cur is null) {
            return;
        }
        f(cur.lch, i);
        A[i] = cur.val;
        i++;
        f(cur.rch, i);
    }
    int index = 0;
    f(root, index);
}

struct Node {
    Node* lch = null;
    Node* rch = null;
    int val;
}

Node* rotL (Node* cur) {
    Node* rch = cur.rch;
    cur.rch = rch.lch;
    rch.lch = cur;
    return rch;
}

Node* rotR (Node* cur) {
    Node* lch = cur.lch;
    cur.lch = lch.rch;
    lch.rch = cur;
    return lch;
}

Node* find (Node* cur, int x) {
    if (cur is null) {
        return null;
    }
    if (x < cur.val) {
        return find(cur.lch, x);
    }
    if (cur.val < x) {
        return find(cur.rch, x);
    }
    return cur;
}

Node* pred (Node* cur, int x) {
    if (cur is null) {
        return null;
    }
    if (cur.val <= x) {
        Node* nex = pred(cur.rch, x);
        if (nex is null || nex.val < cur.val) {
            return cur;
        }
        return nex;
    }
    return pred(cur.lch, x);
}

Node* succ (Node* cur, int x) {
    if (cur is null) {
        return null;
    }
    if (x <= cur.val) {
        Node* nex = succ(cur.lch, x);
        if (nex is null || cur.val < nex.val) {
            return cur;
        }
        return nex;
    }
    return succ(cur.rch, x);
}

Node* insert (Node* cur, int x) {
    if (cur is null) {
        return new Node(null, null, x);
    }
    if (x < cur.val) {
        cur.lch = insert(cur.lch, x);
    }
    if (cur.val < x) {
        cur.rch = insert(cur.rch, x);
    }
    return cur;
}

Node* remove1 (Node* cur, int x) {
    if (cur is null) {
        return null;
    }
    if (x < cur.val) {
        cur.lch = remove1(cur.lch, x);
        return cur;
    }
    if (cur.val < x) {
        cur.rch = remove1(cur.rch, x);
        return cur;
    }

    // ケース1、ケース2
    if (cur.lch is null) {
        return cur.rch;
    }
    if (cur.rch is null) {
        return cur.lch;
    }

    // ケース3
    Node*[2] ret = removeMost(cur.lch);

    // curとret[1]を入れ替え（curは外す）
    ret[1].lch = ret[0];
    ret[1].rch = cur.rch;
    return ret[1];
}

// [新しい根, 左部分木最大のノード（取り外し済み）]
Node*[2] removeMost (Node* cur) {
    if (cur.rch is null) {
        return [cur.lch, cur];
    }
    Node*[2] ret = removeMost(cur.rch);
    cur.rch = ret[0];
    return [cur, ret[1]];
}

Node* remove2 (Node* cur, int x) {
    if (cur is null) {
        return null;
    }
    if (x < cur.val) {
        cur.lch = remove2(cur.lch, x);
        return cur;
    }
    if (cur.val < x) {
        cur.rch = remove2(cur.rch, x);
        return cur;
    }

    // ケース1、ケース2
    if (cur.lch is null) {
        return cur.rch;
    }
    if (cur.rch is null) {
        return cur.lch;
    }

    // 右回転 -> 再帰呼び出し
    cur = rotR(cur);
    cur.rch = remove2(cur.rch, x);
    return cur;
}

Node* merge (Node* t1, Node* t2) {
    if (t1 is null) {
        return t2;
    }
    if (t2 is null) {
        return t1;
    }

    t2.lch = merge(t1.rch, t2.lch);
    t1.rch = t2;
    return t1;
}

Node*[2] split (Node* t, int x) {
    if (t is null) {
        return [null, null];
    }
    if (t.val < x) {
        Node*[2] sp = split(t.rch, x);
        t.rch = sp[0];
        return [t, sp[1]];
    }
    Node*[2] sp = split(t.lch, x);
    t.lch = sp[1];
    return [sp[0], t];
}

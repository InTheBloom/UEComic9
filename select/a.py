import time
import japanize_matplotlib
import matplotlib.pyplot as plt

def f ():
    # https://chokkan.github.io/python/18plot.html
    fig, ax = plt.subplots()

    N = int(input())
    X = []
    label = ["randomSelect", "select", "sortSelect"]
    marker = ["o-", "^-", "P-"]
    for i in range(N):
        X.append(100000 * (i + 1))

    dat = [[] for _ in range(3)]
    for i in range(N):
        v = list(map(lambda x: float(x) / 1000, input().split()))
        for j in range(3):
            dat[j].append(v[j])

    for i in range(3):
        ax.plot(X, dat[i], marker[i], label=label[i])

    ax.legend(loc="upper left")
    plt.xlabel("集合の要素数N")
    plt.ylabel("所用時間（ms）")
    fig.savefig("select.pdf")

f()

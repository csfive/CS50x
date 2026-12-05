from cs50 import get_float


def main():
    cents = get_cents()
    print(count_coins(cents))


def get_cents():
    while True:
        dollars = get_float("Change owed: ")
        if dollars >= 0:
            return round(dollars * 100)


def count_coins(cents):
    coins = 0
    for coin in (25, 10, 5, 1):
        q, cents = divmod(cents, coin)
        coins += q
    return coins


if __name__ == "__main__":
    main()

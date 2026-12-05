from cs50 import get_int


def main():
    height = get_height()
    for i in range(1, height + 1):
        spaces = " " * (height - i)
        hashes = "#" * i
        print(f"{spaces}{hashes}  {hashes}")


def get_height():
    while True:
        height = get_int("Height: ")
        if 1 <= height <= 8:
            return height


if __name__ == "__main__":
    main()

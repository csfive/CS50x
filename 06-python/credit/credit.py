from cs50 import get_string


def main():
    number = get_string("Number: ").strip()
    print(get_card_brand(number))


def get_card_brand(number):
    if not number.isdigit() or not is_valid_luhn(number):
        return "INVALID"

    length = len(number)
    if length == 15 and number.startswith(("34", "37")):
        return "AMEX"
    if length == 16 and "51" <= number[:2] <= "55":
        return "MASTERCARD"
    if length in (13, 16) and number.startswith("4"):
        return "VISA"
    return "INVALID"


def is_valid_luhn(number):
    digits = [int(c) for c in reversed(number)]
    total = sum(digits[::2]) + sum(sum(divmod(d * 2, 10)) for d in digits[1::2])
    return total % 10 == 0


if __name__ == "__main__":
    main()

def default_chr(data, indexes):
    return "".join([chr(data[i]) for i in indexes])


def default_int(data, indexes):
    return int("".join([chr(data[i]) for i in indexes]))


def hex_to_int(data, indexes):
    return int("".join([f"{int(hex(data[i]).split('x')[1]):02d}" for i in indexes]))


def galaga_score(data, indexes):
    # Galaga stores one decimal digit per byte, as a tile code: 0x00-0x09 are the
    # digits and 0x24 is a blank tile, used for leading zeros (e.g. 20,000 is
    # stored as 24 02 00 00 00 00, most significant first). Skip any non-digit
    # tiles rather than only the first, so scores under 10,000 parse correctly.
    digits = [str(data[i]) for i in indexes if data[i] <= 9]
    return int("".join(digits)) if digits else 0


def galaga_user(data, indexes):
    def get_user_val(data, index):
        val = data[index]
        if 10 <= val <= 35:  # A-Z
            shift = 55
        else:
            shift = 4  # sort of a guess, based on "." only
        return chr(shift + val)

    return "".join([get_user_val(data, i) for i in indexes])


def binary_int(data, indexes):
    # Plain unsigned binary integer, most significant byte first in `indexes`
    # (list the offsets reversed for little-endian values).
    return int.from_bytes(bytes(data[i] for i in indexes), "big")


def trimmed_chr(data, indexes):
    # ASCII, with space/NUL padding stripped.
    return default_chr(data, indexes).strip(" \x00")


def alnum_tile_user(data, indexes):
    # Tile font where 0x00-0x09 are digits and 0x0A-0x23 are A-Z (Capcom's 1942).
    # Anything else (spaces, the (c) symbol) is treated as blank.
    def tile(val):
        if val <= 9:
            return str(val)
        if 10 <= val <= 35:
            return chr(ord("A") + val - 10)
        return " "

    return "".join(tile(data[i]) for i in indexes).strip()


def digdug_user(data, indexes):
    # Dig Dug's font: 0x1A-0x33 are A-Z, 0x35 is ".". Worked out from the default
    # "A.A"/"C.C"/"M.M"/"N.N" names plus an entered "ACS".
    def tile(val):
        if 0x1A <= val <= 0x33:
            return chr(ord("A") + val - 0x1A)
        if val == 0x35:
            return "."
        return " "

    return "".join(tile(data[i]) for i in indexes).strip()


def lwings_user(data, indexes):
    # Legendary Wings pads names with "." (leading/trailing) and "$".
    return default_chr(data, indexes).replace("$", "").strip(".")


def nibble_bcd(data, indexes):
    # Williams CMOS stores one 4-bit value per byte (high nibble is always F):
    # each index holds one decimal digit in its low nibble.
    return int("".join(str(data[i] & 0x0F) for i in indexes))


def williams_user(data, indexes):
    # Williams CMOS text: each character is two nibble-bytes (high then low).
    # Font: 0x00-0x09 digits, 0x0A space, 0x0B-0x24 A-Z. Worked out from Joust's
    # defaults, e.g. "JRN" (John Newcomer).
    def char(val):
        if val <= 9:
            return str(val)
        if 0x0B <= val <= 0x24:
            return chr(ord("A") + val - 0x0B)
        return " "

    nibbles = [data[i] & 0x0F for i in indexes]
    vals = [nibbles[k] * 16 + nibbles[k + 1] for k in range(0, len(nibbles), 2)]
    return "".join(char(v) for v in vals).strip()


def digit_bytes(data, indexes):
    # One decimal digit (0-9) per byte, most significant first.
    return int("".join(str(data[i]) for i in indexes))


def btime_user(data, indexes):
    # BurgerTime font: 0x00-0x09 digits, 0x0B-0x24 A-Z (same layout as the
    # Williams font), 0xCD ".". Worked out from the defaults "KEN" and "GON".
    def char(val):
        if val <= 9:
            return str(val)
        if 0x0B <= val <= 0x24:
            return chr(ord("A") + val - 0x0B)
        if val == 0xCD:
            return "."
        return " "

    return "".join(char(data[i]) for i in indexes).strip()


def ket_user(data, indexes):
    # Ketsui stores each initial as a 32-bit letter index times 4 (A=0x00,
    # B=0x04, ...); `indexes` point at the low byte of each word. Worked out
    # from an entered "ACS" = 0x00, 0x08, 0x48.
    def char(val):
        letter = val // 4
        return chr(ord("A") + letter) if val % 4 == 0 and letter < 26 else "?"

    return "".join(char(data[i]) for i in indexes)


def bublbob2_user(data, indexes):
    # Bubble Symphony font: A-Z = 0x02-0x1B. Worked out from an entered "ACS"
    # = 02 04 14.
    def char(val):
        return chr(ord("A") + val - 0x02) if 0x02 <= val <= 0x1B else " "

    return "".join(char(data[i]) for i in indexes).strip()


PARSERS_BY_ID = {
    "default_chr": default_chr,
    "default_int": default_int,
    "hex_to_int": hex_to_int,
    "galaga_user": galaga_user,
    "galaga_score": galaga_score,
    "binary_int": binary_int,
    "trimmed_chr": trimmed_chr,
    "alnum_tile_user": alnum_tile_user,
    "digdug_user": digdug_user,
    "lwings_user": lwings_user,
    "nibble_bcd": nibble_bcd,
    "williams_user": williams_user,
    "digit_bytes": digit_bytes,
    "btime_user": btime_user,
    "ket_user": ket_user,
    "bublbob2_user": bublbob2_user,
}

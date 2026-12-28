const pinTerpendek = 4;
const pinTerpanjang = 6;

bool pinSah(String pin) =>
    pin.length >= pinTerpendek &&
    pin.length <= pinTerpanjang &&
    RegExp(r'^[0-9]+$').hasMatch(pin);

/// Angka kembar atau berurutan, misalnya 1111, 1234, atau 9876.
bool pinMudahDitebak(String pin) =>
    pin.length >= pinTerpendek &&
    (pin.split('').toSet().length == 1 ||
        '01234567890'.contains(pin) ||
        '09876543210'.contains(pin));

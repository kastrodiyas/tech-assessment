/**
 * Client-side SA ID validation mirroring IdValidationService (UX only; server is authoritative).
 */
export function normalizeDigits(value) {
  if (value == null || value === undefined) {
    return "";
  }
  return String(value).replace(/\D/g, "");
}

function isValidCalendarDate(year, month, day) {
  if (day < 1 || day > 31) {
    return false;
  }
  const d = new Date(Date.UTC(year, month - 1, day));
  return (
    d.getUTCFullYear() === year &&
    d.getUTCMonth() === month - 1 &&
    d.getUTCDate() === day
  );
}

function passesLuhn(digits13) {
  let sum = 0;
  let alternate = false;
  for (let i = 12; i >= 0; i--) {
    let n = parseInt(digits13.charAt(i), 10);
    if (alternate) {
      n *= 2;
      if (n > 9) {
        n -= 9;
      }
    }
    sum += n;
    alternate = !alternate;
  }
  return sum % 10 === 0;
}

/**
 * @returns {{ isValid: boolean, message?: string }}
 */
export function validateSaIdLocal(rawInput) {
  if (rawInput == null || rawInput === "") {
    return {
      isValid: false,
      message: "Please enter your South African ID number."
    };
  }
  const digits = normalizeDigits(rawInput);
  if (digits.length !== 13) {
    return {
      isValid: false,
      message: "A South African ID number must be exactly 13 digits."
    };
  }

  const yy = parseInt(digits.substring(0, 2), 10);
  const mm = parseInt(digits.substring(2, 4), 10);
  const dd = parseInt(digits.substring(4, 6), 10);

  if (mm < 1 || mm > 12) {
    return {
      isValid: false,
      message: "The birth month in the ID number is not valid."
    };
  }

  const birthYear = yy <= 50 ? 2000 + yy : 1900 + yy;
  if (!isValidCalendarDate(birthYear, mm, dd)) {
    return {
      isValid: false,
      message: "The birth date encoded in the ID number is not valid."
    };
  }

  const genderSeq = parseInt(digits.substring(6, 10), 10);
  if (genderSeq >= 0 && genderSeq <= 4999) {
    // female
  } else if (genderSeq >= 5000 && genderSeq <= 9999) {
    // male
  } else {
    return {
      isValid: false,
      message: "The gender sequence in the ID number is not valid."
    };
  }

  const citizenDigit = digits.substring(10, 11);
  if (citizenDigit !== "0" && citizenDigit !== "1") {
    return {
      isValid: false,
      message:
        "The citizenship digit must be 0 (SA citizen) or 1 (permanent resident)."
    };
  }

  const indicator = digits.substring(11, 12);
  if (indicator !== "8" && indicator !== "9") {
    return {
      isValid: false,
      message: "Digit 12 must be 8 or 9 for a natural person."
    };
  }

  if (!passesLuhn(digits)) {
    return {
      isValid: false,
      message: "The ID number does not pass the checksum (Luhn) validation."
    };
  }

  return { isValid: true };
}

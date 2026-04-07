import { validateSaIdLocal } from "../saIdValidation";

describe("saIdValidation", () => {
  it("accepts a known valid SA ID", () => {
    expect(validateSaIdLocal("8001015009087")).toEqual({ isValid: true });
  });

  it("rejects wrong length", () => {
    expect(validateSaIdLocal("123456789012").isValid).toBe(false);
  });

  it("rejects invalid Luhn check digit", () => {
    expect(validateSaIdLocal("8001015009088").isValid).toBe(false);
  });
});

import { LightningElement, track, wire } from "lwc";
import searchHolidays from "@salesforce/apex/SaIdHolidayController.searchHolidays";
import getRecentSearchAudit from "@salesforce/apex/SaIdHolidayController.getRecentSearchAudit";
import { refreshApex } from "@salesforce/apex";
import { validateSaIdLocal } from "./saIdValidation";

export default class SaIdHolidayCheck extends LightningElement {
  saId = "";

  @track validationMessage = "";

  holidays = [];

  loading = false;

  holidayError = "";

  decodedSummary = null;

  successMessage = "";

  wiredAuditResult;

  auditColumns = [
    { label: "Masked SA ID", fieldName: "maskedSaId", type: "text" },
    { label: "Searches", fieldName: "searchCount", type: "number" },
    { label: "DOB", fieldName: "dobIso", type: "text" },
    { label: "Gender", fieldName: "genderLabel", type: "text" },
    {
      label: "Last activity",
      fieldName: "lastModifiedDisplay",
      type: "text",
      wrapText: true
    }
  ];

  @wire(getRecentSearchAudit)
  wiredAudit(result) {
    this.wiredAuditResult = result;
  }

  get auditRows() {
    if (!this.wiredAuditResult || !this.wiredAuditResult.data) {
      return [];
    }
    return this.wiredAuditResult.data.map((row, index) => ({
      ...row,
      key: `audit-${index}-${row.maskedSaId}`
    }));
  }

  get auditError() {
    if (this.wiredAuditResult && this.wiredAuditResult.error) {
      return (
        this.wiredAuditResult.error.body?.message ||
        "Could not load audit data."
      );
    }
    return "";
  }

  get searchDisabled() {
    const r = validateSaIdLocal(this.saId);
    return !r.isValid;
  }

  get hasValidSyntax() {
    return validateSaIdLocal(this.saId).isValid;
  }

  get lastRunOk() {
    return this.decodedSummary != null;
  }

  get processSteps() {
    const valid = this.hasValidSyntax;
    const ran = this.lastRunOk;
    const listed = this.lastRunOk;
    const doneClass = "step-done";
    const pendingClass = "step-pending";
    return [
      {
        id: "1",
        label:
          "Client-side & server-side validation (13 digits, Luhn, DOB, citizenship, digit 12)",
        done: valid,
        textClass: valid ? doneClass : pendingClass
      },
      {
        id: "2",
        label: "Calendarific GET with country=ZA and year = birth year",
        done: ran,
        textClass: ran ? doneClass : pendingClass
      },
      {
        id: "3",
        label: "Id_Search__c upsert: decoded fields + search counter",
        done: ran,
        textClass: ran ? doneClass : pendingClass
      },
      {
        id: "4",
        label: "Holiday list rendered (API may return zero rows)",
        done: listed,
        textClass: listed ? doneClass : pendingClass
      }
    ];
  }

  handleInput(event) {
    this.saId = event.detail.value;
    const r = validateSaIdLocal(this.saId);
    this.validationMessage = r.isValid ? "" : r.message || "";
    this.successMessage = "";
  }

  async handleSearch() {
    this.loading = true;
    this.holidayError = "";
    this.holidays = [];
    this.decodedSummary = null;
    this.successMessage = "";
    try {
      const result = await searchHolidays({ saIdRaw: this.saId });
      if (!result.success) {
        this.holidayError = result.message || "Search failed.";
        return;
      }
      this.decodedSummary = {
        dobIso: result.dobIso,
        gender: result.gender,
        saCitizen: result.saCitizen,
        searchCount: result.searchCount,
        birthYear: result.birthYear
      };
      const raw = result.holidays || [];
      this.holidays = raw.map((h, i) => ({
        ...h,
        rowKey: `${h.isoDate || ""}-${h.name || ""}-${i}`
      }));
      const y = result.birthYear != null ? result.birthYear : "";
      this.successMessage = `Calendarific returned ${this.holidays.length} holiday row(s) for year ${y}.`;
    } catch (e) {
      const msg =
        e.body && e.body.message
          ? e.body.message
          : e.message
            ? e.message
            : "Unexpected error.";
      this.holidayError = msg;
    } finally {
      this.loading = false;
      if (this.wiredAuditResult) {
        await refreshApex(this.wiredAuditResult);
      }
    }
  }

  get showSummary() {
    return this.decodedSummary != null;
  }

  get dobDisplay() {
    return this.decodedSummary ? this.decodedSummary.dobIso : "";
  }

  get summaryGender() {
    return this.decodedSummary ? this.decodedSummary.gender : "";
  }

  get saCitizenDisplay() {
    return this.decodedSummary && this.decodedSummary.saCitizen ? "Yes" : "No";
  }

  get searchCountDisplay() {
    return this.decodedSummary ? this.decodedSummary.searchCount : "";
  }

  get birthYearDisplay() {
    return this.decodedSummary && this.decodedSummary.birthYear != null
      ? String(this.decodedSummary.birthYear)
      : "";
  }
}

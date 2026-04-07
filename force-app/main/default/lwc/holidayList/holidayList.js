import { LightningElement, api } from "lwc";

const COLUMNS = [
  {
    label: "Holiday",
    fieldName: "name",
    type: "text",
    wrapText: true,
    initialWidth: 220
  },
  {
    label: "Date",
    fieldName: "isoDate",
    type: "text",
    initialWidth: 120
  },
  {
    label: "Type",
    fieldName: "holidayType",
    type: "text",
    wrapText: true
  }
];

export default class HolidayList extends LightningElement {
  @api holidays = [];

  @api loading = false;

  columns = COLUMNS;

  get hasRows() {
    return Array.isArray(this.holidays) && this.holidays.length > 0;
  }
}

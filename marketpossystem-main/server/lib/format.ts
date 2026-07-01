export function iqd(value: number): string {
  return "IQD " + Math.round(value).toLocaleString("en-US");
}

export function dateTime(value: Date): string {
  return new Date(value).toLocaleString("en-GB", {
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
    hour: "2-digit",
    minute: "2-digit",
  });
}

export function dayLabel(value: Date): string {
  return new Date(value).toLocaleDateString("en-GB", {
    year: "numeric",
    month: "short",
    day: "2-digit",
  });
}

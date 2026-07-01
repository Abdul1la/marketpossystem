type P = { size?: number };
const base = (size = 22) => ({
  width: size,
  height: size,
  viewBox: "0 0 24 24",
  fill: "none",
  stroke: "currentColor",
  strokeWidth: 2,
  strokeLinecap: "round" as const,
  strokeLinejoin: "round" as const,
});

export const HomeIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="M3 10.5 12 3l9 7.5" /><path d="M5 9.5V21h14V9.5" /></svg>
);
export const ReceiptIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="M5 3v18l2-1.2L9 21l2-1.2L13 21l2-1.2L17 21l2-1.2V3l-2 1.2L15 3l-2 1.2L11 3 9 4.2 7 3 5 4.2Z" /><path d="M8 8h8M8 12h8M8 16h5" /></svg>
);
export const BoxIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="M21 8 12 3 3 8l9 5 9-5Z" /><path d="M3 8v8l9 5 9-5V8" /><path d="M12 13v8" /></svg>
);
export const LogoutIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" /><path d="m16 17 5-5-5-5" /><path d="M21 12H9" /></svg>
);
export const StoreIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="M4 9V5h16v4" /><path d="M3 9h18l-1 2a3 3 0 0 1-6 0 3 3 0 0 1-6 0 3 3 0 0 1-5 0Z" /><path d="M5 12v8h14v-8" /></svg>
);
export const TrendIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="m3 17 6-6 4 4 8-8" /><path d="M21 7h-5M21 7v5" /></svg>
);
export const CalendarIcon = ({ size }: P) => (
  <svg {...base(size)}><rect x="3" y="4" width="18" height="18" rx="3" /><path d="M3 9h18M8 2v4M16 2v4" /></svg>
);
export const HashIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="M4 9h16M4 15h16M10 3 8 21M16 3l-2 18" /></svg>
);
export const BasketIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="m5 11 3-7m11 7-3-7" /><path d="M3 11h18l-1.5 8a2 2 0 0 1-2 1.6H6.5a2 2 0 0 1-2-1.6Z" /></svg>
);
export const UndoIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="M3 7v6h6" /><path d="M3 13a9 9 0 1 0 3-7L3 9" /></svg>
);
export const AlertIcon = ({ size }: P) => (
  <svg {...base(size)}><path d="M12 9v4M12 17h.01" /><path d="M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0Z" /></svg>
);

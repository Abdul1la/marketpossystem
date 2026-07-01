"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { HomeIcon, ReceiptIcon, BoxIcon } from "./icons";

const items = [
  { href: "/", label: "Overview", Icon: HomeIcon },
  { href: "/sales", label: "Sales", Icon: ReceiptIcon },
  { href: "/products", label: "Products", Icon: BoxIcon },
];

export default function BottomNav() {
  const pathname = usePathname();
  return (
    <nav className="bottom-nav">
      <div className="bar">
        {items.map(({ href, label, Icon }) => {
          const active = href === "/" ? pathname === "/" : pathname.startsWith(href);
          return (
            <Link key={href} href={href} className={active ? "active" : ""}>
              <Icon size={22} />
              <span>{label}</span>
            </Link>
          );
        })}
      </div>
    </nav>
  );
}

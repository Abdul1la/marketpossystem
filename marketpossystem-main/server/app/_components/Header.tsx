import { logout } from "../actions";
import { StoreIcon, LogoutIcon } from "./icons";

export default function Header({ marketName }: { marketName: string }) {
  return (
    <header className="header">
      <div className="avatar">
        <StoreIcon size={22} />
      </div>
      <div className="titles">
        <b>{marketName}</b>
        <span>Owner · read-only</span>
      </div>
      <div className="spacer" />
      <form action={logout}>
        <button className="icon-btn" type="submit" aria-label="Logout" title="Logout">
          <LogoutIcon size={20} />
        </button>
      </form>
    </header>
  );
}

import { NavLink, useLocation } from "react-router-dom";
import {
  LayoutDashboard,
  Package,
  Users,
  HardHat,
} from "lucide-react";
import logo from "@/assets/logo.png";
import { cn } from "@/lib/utils";

const navItems = [
  { icon: LayoutDashboard, label: "Dashboard", path: "/" },
  { icon: HardHat, label: "Workers", path: "/workers" },
  { icon: Users, label: "Coordinators", path: "/coordinators" },
  { icon: Package, label: "Inventory", path: "/materials" },
];

interface SidebarProps {
  className?: string; // For overriding standard styles
  onClose?: () => void; // For closing mobile sidebar on click
}

const Sidebar = ({ className, onClose }: SidebarProps) => {
  const location = useLocation();

  const isActive = (path: string) => {
    if (path === "/") {
      return location.pathname === "/";
    }
    return location.pathname.startsWith(path);
  };

  return (
    <aside
      className={cn(
        "bg-sidebar flex flex-col z-50 border-r border-sidebar-border shadow-xl h-screen w-64",
        // Default to fixed only if className doesn't override it (simple check or explicit logic)
        // But for mobile sheet, we want to allow the parent to control positioning.
        // We'll trust the parent to pass className to override positioning if needed.
        className
      )}
    >
      {/* Logo */}
      <div className="p-6 border-b border-sidebar-border/50">
        <div className="flex flex-col items-center gap-4 text-center">
          <div className="w-32 h-32 rounded-full bg-sidebar-primary flex items-center justify-center overflow-hidden shadow-lg ring-4 ring-sidebar-primary/20 border border-sidebar-border">
            <img src={logo} alt="ShramSetu" className="w-24 h-24 object-contain" />
          </div>
          <div>
            <h1 className="text-xl font-bold text-sidebar-foreground tracking-tight">ShramSetu</h1>
            <p className="text-xs text-sidebar-foreground/60 font-medium">Construction Management System</p>
          </div>
        </div>
      </div>

      {/* Navigation */}
      <nav className="flex-1 p-4 space-y-1 mt-2 overflow-y-auto">
        {navItems.map((item) => (
          <NavLink
            key={item.path}
            to={item.path}
            onClick={onClose}
            className={({ isActive: _ }) => cn(
              "nav-item",
              isActive(item.path) && "nav-item-active"
            )}
          >
            <item.icon className="w-5 h-5 flex-shrink-0" />
            <span className="font-medium truncate">{item.label}</span>
          </NavLink>
        ))}
      </nav>

      {/* Footer Decoration */}
      <div className="p-4 text-center border-t border-sidebar-border/50">
        <p className="text-[10px] text-sidebar-foreground/30">v1.0.0</p>
      </div>
    </aside>
  );
};

export default Sidebar;

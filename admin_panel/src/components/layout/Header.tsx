import { useNavigate } from "react-router-dom";
import { admin } from "@/data/dummyData";
import { Sun, Moon, Menu } from "lucide-react";

interface HeaderProps {
  title: string;
  subtitle?: string;
  isDark: boolean;
  toggleTheme: () => void;
  onMenuClick?: () => void;
}

const Header = ({ title, subtitle, isDark, toggleTheme, onMenuClick }: HeaderProps) => {
  const navigate = useNavigate();

  return (
    <header className="flex items-center justify-between py-4 px-4 md:px-6 bg-card border-b border-border sticky top-0 z-40">
      <div className="flex items-center gap-3">
        <button
          onClick={onMenuClick}
          className="p-2 -ml-2 rounded-lg hover:bg-muted/50 transition-all duration-200 text-foreground md:hidden"
          aria-label="Toggle menu"
        >
          <Menu className="w-6 h-6" />
        </button>
        <div>
          <h1 className="text-xl md:text-2xl font-bold text-foreground flex items-center gap-2">
            <span className="w-1 h-5 md:h-6 bg-primary rounded-full"></span>
            {title}
          </h1>
          {subtitle && (
            <p className="text-xs md:text-sm text-muted-foreground mt-1 ml-3 hidden sm:block">
              {subtitle}
            </p>
          )}
        </div>
      </div>

      <div className="flex items-center gap-2 md:gap-4">
        {/* Theme Toggle */}
        <button
          onClick={toggleTheme}
          className="p-2 rounded-lg hover:bg-muted/50 transition-all duration-200 text-muted-foreground hover:text-foreground"
          aria-label="Toggle theme"
        >
          {isDark ? (
            <Sun className="w-5 h-5" />
          ) : (
            <Moon className="w-5 h-5" />
          )}
        </button>

        {/* Profile Section */}
        <button
          onClick={() => navigate('/admin')}
          className="flex items-center gap-3 px-2 md:px-3 py-1.5 rounded-lg hover:bg-muted/50 transition-all duration-200 group"
        >
          <div className="text-right hidden md:block">
            <p className="text-sm font-medium text-foreground">{admin.name}</p>
            <p className="text-xs text-muted-foreground">{admin.role}</p>
          </div>
          <div className="w-8 h-8 md:w-10 md:h-10 rounded-full bg-primary flex items-center justify-center group-hover:scale-105 transition-transform shadow-sm ring-2 ring-background">
            <span className="text-xs md:text-sm font-bold text-primary-foreground">{admin.initials}</span>
          </div>
        </button>
      </div>
    </header>
  );
};

export default Header;

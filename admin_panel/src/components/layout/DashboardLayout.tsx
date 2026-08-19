import { ReactNode, useState, useEffect } from "react";
import Sidebar from "./Sidebar";
import Header from "./Header";
import { Sheet, SheetContent, SheetTitle } from "@/components/ui/sheet";

interface DashboardLayoutProps {
  children: ReactNode;
  title: string;
  subtitle?: string;
}

const DashboardLayout = ({ children, title, subtitle }: DashboardLayoutProps) => {
  const [isDark, setIsDark] = useState(false);
  const [isMobileOpen, setIsMobileOpen] = useState(false);

  useEffect(() => {
    // innovative smooth transition
    const isDarkMode = document.documentElement.classList.contains('dark');
    setIsDark(isDarkMode);
  }, []);

  const toggleTheme = () => {
    const newIsDark = !isDark;
    setIsDark(newIsDark);
    if (newIsDark) {
      document.documentElement.classList.add('dark');
    } else {
      document.documentElement.classList.remove('dark');
    }
  };

  return (
    <div className="min-h-screen transition-colors duration-300 bg-background">
      {/* Desktop Sidebar */}
      <div className="hidden md:block">
        <Sidebar className="fixed left-0 top-0" />
      </div>

      {/* Mobile Sidebar */}
      <Sheet open={isMobileOpen} onOpenChange={setIsMobileOpen}>
        <SheetContent side="left" className="p-0 w-64 border-r border-sidebar-border">
          <SheetTitle className="sr-only">Navigation Menu</SheetTitle>
          <Sidebar className="h-full w-full border-none" onClose={() => setIsMobileOpen(false)} />
        </SheetContent>
      </Sheet>

      <div className="md:ml-64 transition-all duration-300">
        <Header
          title={title}
          subtitle={subtitle}
          isDark={isDark}
          toggleTheme={toggleTheme}
          onMenuClick={() => setIsMobileOpen(true)}
        />
        <main className="p-4 md:p-6 fade-in">
          {children}
        </main>
      </div>
    </div>
  );
};

export default DashboardLayout;

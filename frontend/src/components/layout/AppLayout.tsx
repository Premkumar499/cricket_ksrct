import { ReactNode } from "react";
import Header from "./Header";
import BottomNav from "./BottomNav";
import Footer from "./Footer";

interface AppLayoutProps {
  children: ReactNode;
  hideHeader?: boolean;
  hideNav?: boolean;
  hideGlobalBackground?: boolean;
  fullWidth?: boolean;
}

import { PremiumBackground } from "./PremiumBackground";

const AppLayout = ({ children, hideHeader = false, hideNav = false, hideGlobalBackground = false, fullWidth = false }: AppLayoutProps) => {
  return (
    <div className={`min-h-[100dvh] flex flex-col relative ${!hideNav ? "pb-16" : ""}`}>
      {!hideGlobalBackground && <PremiumBackground />}
      {!hideHeader && <Header />}
      <main className={`flex-auto shrink-0 w-full ${fullWidth ? "md:mx-4 md:w-auto" : "mx-auto max-w-7xl"}`}>
        {children}
      </main>
      <Footer />
      {!hideNav && <BottomNav />}
    </div>
  );
};

export default AppLayout;

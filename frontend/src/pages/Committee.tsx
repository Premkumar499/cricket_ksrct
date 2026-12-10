import { motion } from "framer-motion";
import AppLayout from "@/components/layout/AppLayout";
import { User, Award, Shield, BookOpen, Star, Crown, type LucideIcon } from "lucide-react";
import { Card, CardContent } from "@/components/ui/card";

interface MemberProps {
  name: string;
  role: string;
  affiliation?: string;
  icon?: LucideIcon;
  highlight?: boolean;
}

const MemberCard = ({ name, role, affiliation, icon: Icon, highlight }: MemberProps) => (
  <motion.div
    initial={{ opacity: 0, y: 20 }}
    whileInView={{ opacity: 1, y: 0 }}
    viewport={{ once: true }}
    
    className={`relative overflow-hidden rounded-xl border ${
      highlight 
        ? "border-primary/40 bg-primary/5 shadow-[0_0_20px_hsl(var(--primary)/0.1)]" 
        : "border-border/50 bg-card/50"
    } backdrop-blur-sm p-3 sm:p-6 transition-all duration-300`}
  >
    <div className="flex flex-col items-center text-center gap-1.5 sm:gap-3">
      <div className={`p-1.5 sm:p-3 rounded-full ${highlight ? "bg-primary/20 text-primary" : "bg-muted text-muted-foreground"}`}>
        {Icon ? <Icon className="w-4 h-4 sm:w-6 sm:h-6" /> : <User className="w-4 h-4 sm:w-6 sm:h-6" />}
      </div>
      <div>
        <h3 className={`font-serif font-bold leading-snug ${highlight ? "text-xs sm:text-xl text-primary" : "text-xs sm:text-lg text-foreground"}`}>
          {name}
        </h3>
        <p className="text-[10px] sm:text-sm font-medium text-muted-foreground mt-0.5 sm:mt-1 uppercase tracking-wider">{role}</p>
        {affiliation && (
           <p className="text-[10px] sm:text-xs text-muted-foreground/80 mt-0.5 sm:mt-2 max-w-[250px] mx-auto leading-tight sm:leading-normal">{affiliation}</p>
        )}
      </div>
    </div>
  </motion.div>
);

const Committee = () => {
  return (
    <AppLayout>
      <div className="py-6 sm:py-12 px-4 max-w-7xl mx-auto space-y-8 sm:space-y-16">
        
        {/* Header */}
        <div className="text-center space-y-2.5 sm:space-y-4">
          <motion.div
            initial={{ opacity: 0, y: -20 }}
            animate={{ opacity: 1, y: 0 }}
            className="inline-flex items-center gap-1.5 sm:gap-2 px-2.5 sm:px-3 py-0.5 sm:py-1 rounded-full bg-primary/10 text-primary text-xs sm:text-sm font-medium"
          >
            <Shield className="w-3.5 h-3.5 sm:w-4 sm:h-4" />
            <span>South Zone 2026-27</span>
          </motion.div>
          <motion.h1 
            initial={{ opacity: 0, y: 20 }}
            animate={{ opacity: 1, y: 0 }}
            className="text-2xl sm:text-4xl md:text-5xl font-serif font-bold text-foreground"
          >
            Organizing Committee
          </motion.h1>
          <p className="text-xs sm:text-base text-muted-foreground max-w-2xl mx-auto">
            The distinguished leaders and committee members ensuring the success of the South Zone Inter-University Men's Cricket Tournament 2026-27.
          </p>
        </div>

        {/* Patrons Section */}
        <section className="space-y-4 sm:space-y-8">
            <div className="flex items-center gap-4">
                <div className="h-px flex-1 bg-border/60"></div>
                <h2 className="text-lg sm:text-2xl font-serif font-bold text-primary flex items-center gap-2">
                    <Crown className="w-5 h-5 sm:w-6 sm:h-6" /> Patrons
                </h2>
                 <div className="h-px flex-1 bg-border/60"></div>
            </div>
            
            <div className="grid grid-cols-2 md:grid-cols-2 gap-2.5 sm:gap-6 max-w-4xl mx-auto">
                <MemberCard 
                    name="Convener Committee"
                    role="Chief Patron"
                    affiliation="Anna University, Chennai - 600 025"
                    icon={Crown}
                    highlight
                />
                <MemberCard 
                    name="Prof. Dr. V. Kumaresan"
                    role="Patron"
                    affiliation="Registrar i/c, Anna University, Chennai"
                    icon={Crown}
                    highlight
                />
            </div>
        </section>

        {/* Organizing Committee Header */}
        <section className="space-y-8">
             <div className="flex items-center gap-4">
                <div className="h-px flex-1 bg-border/60"></div>
                <h2 className="text-xl font-serif font-bold text-foreground flex items-center gap-2">
                    <Award className="w-5 h-5 text-accent" /> Organizing Leadership
                </h2>
                 <div className="h-px flex-1 bg-border/60"></div>
            </div>

            <div className="grid grid-cols-2 md:grid-cols-3 gap-2.5 sm:gap-6">
                <MemberCard 
                    name="Dr. N. Gobi"
                    role="Organizing Chairman"
                    affiliation="Chairman, Anna University Sports Board, Anna University, Chennai - 600 025"
                    icon={Star}
                />
                 <MemberCard 
                    name="Dr. B. Balakumaran"
                    role="Organizing Secretary"
                    affiliation="Secretary, Anna University Sports Board"
                    icon={BookOpen}
                />
                 <div className="col-span-2 md:col-span-1 mx-auto w-[calc(50%-0.3125rem)] md:w-full">
                   <MemberCard 
                      name="Dr. S. Muthukannan"
                      role="Local Organizing Secretary"
                      affiliation="DPE, K.S. Rangasamy College of Technology"
                      icon={User}
                   />
                 </div>
            </div>
        </section>

         {/* Local Committee */}
         <section className="space-y-8">
             <div className="flex items-center gap-4">
                <div className="h-px flex-1 bg-border/60"></div>
                <h2 className="text-xl font-serif font-bold text-foreground flex items-center gap-2">
                    <MapPinIcon className="w-5 h-5 text-accent" /> Local Leadership
                </h2>
                 <div className="h-px flex-1 bg-border/60"></div>
            </div>

            <div className="grid grid-cols-2 md:grid-cols-3 gap-2.5 sm:gap-6 max-w-5xl mx-auto">
                 <MemberCard 
                    name="Thiru R. Srinivasan"
                    role="Local Organizing Chairman"
                    affiliation="Chairman, K.S.R Educational Institutions"
                    icon={Shield}
                />
                 <MemberCard 
                    name="Mr. K.S. Sachin"
                    role="Local Organizing Chairman"
                    affiliation="Vice Chairman, K.S.R Educational Institutions"
                    icon={User}
                />
                 <div className="col-span-2 md:col-span-1 mx-auto w-[calc(50%-0.3125rem)] md:w-full">
                   <MemberCard 
                      name="Dr. R. Gopalakrishnan"
                      role="Local Sports Co-ordinator"
                      affiliation="Principal, K.S. Rangasamy College of Technology"
                      icon={Award}
                   />
                 </div>
            </div>
        </section>

        {/* Local Organizing Committee Members */}
        <section className="space-y-8">
             <div className="flex items-center gap-4">
                <div className="h-px flex-1 bg-border/60"></div>
                <h2 className="text-xl font-serif font-bold text-foreground flex items-center gap-2">
                    <User className="w-5 h-5 text-accent" /> Local Organizing Committee
                </h2>
                 <div className="h-px flex-1 bg-border/60"></div>
            </div>

            <div className="grid grid-cols-2 md:grid-cols-4 gap-2.5 sm:gap-4">
                <MemberCard 
                    name="Dr. N. Latha"
                    role="Member"
                    affiliation="Deputy Chairman, AUSB"
                    icon={User}
                />
                <MemberCard 
                    name="Dr. G. Dhinagaran"
                    role="Member"
                    affiliation="Deputy Chairman, AUSB"
                    icon={User}
                />
                <MemberCard 
                    name="Dr. T. Thendral Thiyaku"
                    role="Member"
                    affiliation="Deputy Chairman, AUSB"
                    icon={User}
                />
                <MemberCard 
                    name="Dr. Evelyn Synthiya"
                    role="Member"
                    affiliation="ADPE, AUSB"
                    icon={User}
                />
            </div>
        </section>

        {/* Functional Committees */}
        <section className="space-y-8">
            <div className="flex items-center gap-4">
                <div className="h-px flex-1 bg-border/60"></div>
                <h2 className="text-xl font-serif font-bold text-foreground flex items-center gap-2">
                    <Shield className="w-5 h-5 text-accent" /> Tournament Functional Committees
                </h2>
                <div className="h-px flex-1 bg-border/60"></div>
            </div>

            <div className="grid grid-cols-2 lg:grid-cols-3 gap-2.5 sm:gap-6">
                <MemberCard
                    name="Dr. Rajan C"
                    role="Registration & Reception Committee"
                    affiliation="AIML & Anna University Officials — Eligibility verification, ID cards, Help Desk, 24x7 schedule & App"
                    icon={BookOpen}
                />
                <MemberCard
                    name="Dr. Senthil Raja P"
                    role="Transport Committee"
                    affiliation="AIML & Team Members — Station/bus stand pickup & drop, campus & ground transport, EV arrangements"
                    icon={User}
                />
                <MemberCard
                    name="Dr. Karthik A"
                    role="Accommodation Committee (Players & Managers)"
                    affiliation="Nano, Team Members & Boys Hostel Students — Hostel allocation, bedding, monitoring & 10 Girls Hostel rooms for managers"
                    icon={User}
                />
                <MemberCard
                    name="Dr. Rajkumar S & Mr. Poovarasan R"
                    role="Officials & VIPs Accommodation Committee"
                    affiliation="CSE & ECE — Accommodation & hospitality for managers, umpires, referees, observers & guests"
                    icon={Award}
                />
                <div className="col-span-2 lg:col-span-1 mx-auto w-[calc(50%-0.3125rem)] lg:w-full">
                  <MemberCard
                      name="Dr. Ayyappadasan G & Dr. Mugilan D"
                      role="Food & Refreshment Committee (Incharge)"
                      affiliation="HoD - FT & HoD - VLSI — Breakfast, lunch, dinner, refreshments, daily food tokens & mess coordination"
                      icon={Star}
                  />
                </div>
            </div>

            <Card className="border-border/50 bg-card/50 backdrop-blur-sm">
                <CardContent className="p-6 space-y-5">
                    <h3 className="text-lg font-serif font-bold text-foreground">
                        Food & Refreshment Committee — Coordinators & Staff
                    </h3>
                    <div className="grid grid-cols-1 md:grid-cols-2 gap-6 text-sm">
                        <div>
                            <p className="font-semibold text-primary mb-2">Faculty Coordinators</p>
                            <ol className="list-decimal pl-5 space-y-1 text-muted-foreground">
                                <li>Dr. Venkatesan T – EEE</li>
                                <li>Mr. Jayamani S – ECE</li>
                                <li>Mr. Baskar S – VLSI</li>
                                <li>Dr. Balasubramani K – FT</li>
                                <li>Mr. Kalai Rajan P – FT</li>
                                <li>Mr. Ahamed Ibrahim S – FT</li>
                                <li>Dr. Nandagopal K R – TXT</li>
                                <li>Dr. Tamizharasan D – Maths</li>
                            </ol>
                        </div>
                        <div>
                            <p className="font-semibold text-primary mb-2">Staff Members</p>
                            <ol className="list-decimal pl-5 space-y-1 text-muted-foreground">
                                <li>Mr. Manikandan P – Mech</li>
                                <li>Mr. Murugesan N – Mech</li>
                                <li>Mr. Mohankumar C – Civil</li>
                                <li>Mr. Ramasamy P – EEE</li>
                            </ol>
                        </div>
                    </div>
                </CardContent>
            </Card>
        </section>

      </div>
    </AppLayout>
  );
};

// Icon component helper
const MapPinIcon = ({ className }: { className?: string }) => (
    <svg xmlns="http://www.w3.org/2000/svg" width="24" height="24" viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="2" strokeLinecap="round" strokeLinejoin="round" className={className}><path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0Z"/><circle cx="12" cy="10" r="3"/></svg>
)

export default Committee;

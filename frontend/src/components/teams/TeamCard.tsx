import { Card } from "@/components/ui/card";
import { Users, User } from "lucide-react";

interface Team {
  id: string;
  name: string;
  shortName: string;
  university: string;
  manager: string;
  coach: string;
  playerCount: number;
}

interface TeamCardProps {
  team: Team;
}

const TeamCard = ({ team }: TeamCardProps) => {
  return (
    <Card className="bg-card/60 backdrop-blur-lg border border-white/20 shadow-lg p-0 overflow-hidden h-full flex flex-col justify-between">
      <div className="p-2.5 sm:p-5 flex flex-col sm:flex-row items-center sm:items-start text-center sm:text-left gap-2 sm:gap-4 relative">
        <div className="w-10 h-10 sm:w-16 sm:h-16 bg-gradient-to-br from-primary to-primary/80 rounded-xl sm:rounded-2xl flex items-center justify-center shadow-lg shrink-0">
          <span className="text-sm sm:text-xl font-bold text-primary-foreground font-serif">{team.shortName}</span>
        </div>

        <div className="flex-1 z-10 min-w-0">
          <h3 className="font-bold text-xs sm:text-lg text-foreground leading-tight">{team.name}</h3>
          <p className="text-[10px] sm:text-sm text-muted-foreground font-medium leading-tight mt-0.5 sm:mt-1">{team.university}</p>
        </div>
      </div>
    </Card>
  );
};

export default TeamCard;

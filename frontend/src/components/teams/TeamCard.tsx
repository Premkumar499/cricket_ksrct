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
    <Card className="bg-card/60 backdrop-blur-lg border border-white/20 shadow-lg p-0 overflow-hidden h-full">
      <div className="p-5 flex items-start gap-4 relative">
        <div className="w-16 h-16 bg-gradient-to-br from-primary to-primary/80 rounded-2xl flex items-center justify-center shadow-lg">
          <span className="text-xl font-bold text-primary-foreground font-serif">{team.shortName}</span>
        </div>

        <div className="flex-1 z-10">
          <h3 className="font-bold text-lg text-foreground">{team.name}</h3>
          <p className="text-sm text-muted-foreground font-medium leading-tight mt-1">{team.university}</p>
        </div>
      </div>

      <div className="bg-muted/50 px-5 py-3 grid grid-cols-2 gap-4 text-xs font-medium border-t border-border/50">
        <div className="flex items-center gap-2 text-foreground/80">
          <User className="h-3.5 w-3.5 text-accent" />
          <span className="truncate">Mgr: {team.manager}</span>
        </div>
        <div className="flex items-center gap-2 text-foreground/80">
          <Users className="h-3.5 w-3.5 text-accent" />
          <span>{team.playerCount} Players</span>
        </div>
      </div>
    </Card>
  );
};

export default TeamCard;

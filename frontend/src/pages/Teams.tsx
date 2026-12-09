import AppLayout from "@/components/layout/AppLayout";
import TeamCard from "@/components/teams/TeamCard";
import { Input } from "@/components/ui/input";
import { Search } from "lucide-react";
import { useState } from "react";
import { useData } from "@/context/DataContext";

const Teams = () => {
  const { teams } = useData();
  const [searchQuery, setSearchQuery] = useState("");

  const filteredTeams = teams.filter(
    (team: any) =>
      team.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
      (team.shortName && team.shortName.toLowerCase().includes(searchQuery.toLowerCase())) ||
      (team.state_name && team.state_name.toLowerCase().includes(searchQuery.toLowerCase()))
  );

  return (
    <AppLayout>
      <div className="p-4 space-y-4">
        <h1 className="text-2xl font-bold text-foreground">
          Participating Teams ({filteredTeams.length})
        </h1>

        <div className="relative">
          <Search className="absolute left-3 top-1/2 -translate-y-1/2 h-4 w-4 text-muted-foreground" />
          <Input
            placeholder="Search by university, short code, or state..."
            value={searchQuery}
            onChange={(e) => setSearchQuery(e.target.value)}
            className="pl-10 h-11 bg-background/50 backdrop-blur-sm border-border/60 focus-visible:ring-primary/50 focus-visible:border-primary transition-all"
          />
        </div>

        <div className="flex flex-col gap-4">
          {filteredTeams.map((team: any) => (
            <TeamCard
              key={team.id}
              team={{
                ...team,
                shortName: team.shortName || team.short_name || "TM",
                university:
                  [team.pool_label, team.state_name].filter(Boolean).join(" • ") || team.name,
                manager: team.manager || team.manager_name || "TBA",
                coach: team.coach || team.coach_name || "TBA",
                playerCount: team.player_count ?? team.players?.length ?? 0,
              }}
            />
          ))}
          {filteredTeams.length === 0 && (
            <p className="text-center text-muted-foreground py-8">No teams found.</p>
          )}
        </div>
      </div>
    </AppLayout>
  );
};

export default Teams;

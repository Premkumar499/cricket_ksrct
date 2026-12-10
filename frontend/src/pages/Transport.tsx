import AppLayout from "@/components/layout/AppLayout";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { Bus, MapPin, Info, Phone } from "lucide-react";

// Update the data structure to include images
const transportArrangements = [
  {
    title: "From Erode And Tiruchengode",
    description: "Necessary transportation arrangements are made available from Erode Railway Station, Erode Bus Stand and Tiruchengode Bus Stand.",
    icon: <Bus className="h-5 w-5 text-primary" />,
    image: "https://images.unsplash.com/photo-1544620347-c4fd4a3d5957?q=80&w=800&auto=format&fit=crop", // Placeholder for Erode Bus Stand/Railway Station
  },
  {
    title: "From Salem (Optional)",
    description: "If required, optional transportation arrangements may also be organized from Salem Railway Station and Salem Bus Stand on a payable basis, subject to availability.",
    icon: <Bus className="h-5 w-5 text-primary" />,
    image: "https://images.unsplash.com/photo-1570125909232-eb2bee7c5751?q=80&w=800&auto=format&fit=crop", // Placeholder for Salem Bus Stand/Railway Station
  },
  {
    title: "On-Campus Movements",
    description: "For all on-campus movements, transportation to and from the campus venues is facilitated by the college, ensuring smooth and timely access.",
    icon: <MapPin className="h-5 w-5 text-primary" />,
  }
];

const instructions = [
  "Arrival: Pick-up arrangements from Erode Railway Station or Tiruchengode Bus Stand can be made upon prior request from the evening of 15.12.2026 onwards.",
  "Charges: A sum of Rs. 2,000/- will be collected for one-way transportation from the station/bus stand to the venue.",
  "Schedule: The travel schedule is requested to be informed well in advance to the Transport In-charge.",
  "Match Transport: Transportation from the accommodation venue to the match ground will be provided free of cost."
];

const coordinators = [
  { name: "Dr. Senthil Raja P", role: "Transport Committee In-charge (AIML)", phone: "" },
  { name: "Mr. M.R. Sibi", role: "Transport Coordinator (Station/Bus Stand Pick-up)", phone: "9994920190" },
  { name: "Mr. D. Dhanasekaran", role: "Transport Coordinator (Station/Bus Stand Pick-up)", phone: "9698691234" }
];

const Transport = () => {
  return (
    <AppLayout>
      <div className="p-4 space-y-6">
        <h1 className="text-2xl font-bold text-foreground flex items-center gap-2">
          <Bus className="h-6 w-6 text-primary" />
          Transport & Travel
        </h1>

        <div className="space-y-4">
          <h2 className="text-lg font-bold text-foreground font-serif">Transportation Arrangements</h2>
          <div className="grid grid-cols-2 lg:grid-cols-3 gap-2.5 sm:gap-4">
            {transportArrangements.map((item, index) => (
              <Card
                key={index}
                className={`glass-card p-3 sm:p-4 transition-colors overflow-hidden ${
                  index === 2 ? "col-span-2 lg:col-span-1 mx-auto w-[calc(50%-0.3125rem)] lg:w-full" : ""
                }`}
              >
                <div className="flex flex-col sm:flex-row items-center sm:items-start text-center sm:text-left gap-2 sm:gap-4 z-10 relative">
                  <div className="w-8 h-8 sm:w-10 sm:h-10 bg-primary/10 rounded-full flex items-center justify-center flex-shrink-0">
                    {item.icon}
                  </div>
                  <div className="flex-1">
                    <h3 className="font-bold text-xs sm:text-base text-foreground mb-1 leading-tight">{item.title}</h3>
                    <p className="text-[11px] sm:text-sm text-muted-foreground leading-snug sm:leading-relaxed">
                      {item.description}
                    </p>
                  </div>
                </div>
              </Card>
            ))}
          </div>
        </div>

        <div className="space-y-4">
          <h2 className="text-lg font-bold text-foreground font-serif flex items-center gap-2">
            <Info className="h-5 w-5 text-primary" />
            Instructions
          </h2>
          <Card className="glass-card p-3 sm:p-5">
            <ul className="grid grid-cols-2 lg:grid-cols-1 gap-2 sm:gap-3">
              {instructions.map((instruction, index) => {
                const [label, content] = instruction.split(": ");
                return (
                  <li key={index} className="flex items-start gap-2 sm:gap-4 text-[11px] sm:text-sm md:text-base text-foreground/90 bg-primary/5 p-2.5 sm:p-4 rounded-xl border border-primary/10">
                    <div className="mt-1.5 w-2 h-2 rounded-full bg-primary flex-shrink-0" />
                    <div className="flex-1 space-y-1">
                      <span className="block font-bold text-primary uppercase tracking-wide text-xs md:text-sm">
                        {label}
                      </span>
                      <span className="block leading-relaxed text-muted-foreground text-justify">
                        {content || label}
                      </span>
                    </div>
                  </li>
                );
              })}
            </ul>
          </Card>
        </div>

        <div className="space-y-4">
          <h2 className="text-lg font-bold text-foreground font-serif flex items-center gap-2">
            <Phone className="h-5 w-5 text-primary" />
            Transport In-charges
          </h2>
          <div className="grid grid-cols-2 lg:grid-cols-3 gap-2.5 sm:gap-4">
            {coordinators.map((coordinator, index) => (
              <Card
                key={index}
                className={`glass-card p-3 sm:p-4 flex flex-col justify-between ${
                  index === 2 ? "col-span-2 lg:col-span-1 mx-auto w-[calc(50%-0.3125rem)] lg:w-full" : ""
                }`}
              >
                <div>
                  <h3 className="font-bold text-foreground text-xs sm:text-lg leading-tight">{coordinator.name}</h3>
                  <p className="text-[11px] sm:text-sm text-muted-foreground mt-0.5 mb-2.5 sm:mb-4 leading-snug">{coordinator.role}</p>
                </div>
                {coordinator.phone && (
                  <Button variant="outline" size="sm" className="w-full h-8 sm:h-9 text-xs sm:text-sm group" asChild>
                    <a href={`tel:+91${coordinator.phone}`}>
                      <Phone className="h-3 w-3 sm:h-4 sm:w-4 mr-1.5 sm:mr-2 transition-colors" />
                      {coordinator.phone}
                    </a>
                  </Button>
                )}
              </Card>
            ))}
          </div>
        </div>
      </div >
    </AppLayout >
  );
};

export default Transport;

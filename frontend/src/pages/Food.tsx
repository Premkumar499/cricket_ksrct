import AppLayout from "@/components/layout/AppLayout";
import { Card } from "@/components/ui/card";
import { Tabs, TabsContent, TabsList, TabsTrigger } from "@/components/ui/tabs";
import { Utensils, Clock, MapPin, Leaf, AlertCircle, Navigation } from "lucide-react";
import { useData } from "@/context/data-context";
import type { FoodSpotItem } from "@/types/api";

const DEFAULT_OFFICIAL_MEALS: FoodSpotItem[] = [
  {
    id: "meal-breakfast",
    meal: "Breakfast",
    time: "07:00 AM – 09:00 AM",
    venue: "KSRCT Mess / Dining Hall",
    cost: "Rs. 100/- (Cash only)",
  },
  {
    id: "meal-lunch",
    meal: "Lunch",
    time: "12:00 PM – 02:30 PM",
    venue: "KSRCT Mess / Dining Hall",
    cost: "Rs. 150/- (Cash only)",
  },
  {
    id: "meal-dinner",
    meal: "Dinner",
    time: "07:30 PM – 09:30 PM",
    venue: "KSRCT Mess / Dining Hall",
    cost: "Rs. 100/- (Cash only)",
  },
];

const Food = () => {
  const { foodSpots } = useData();
  const apiOfficialMeals = foodSpots.filter((f) => f.category === "OFFICIAL_MEAL");
  const officialMeals = apiOfficialMeals.length > 0 ? apiOfficialMeals : DEFAULT_OFFICIAL_MEALS;
  const nearbyPlaces = foodSpots.filter(
    (f) => !f.category || f.category === "NEARBY_RESTAURANT"
  );

  return (
    <AppLayout>
      <div className="p-4 space-y-4 pb-20">
        <h1 className="text-2xl font-bold text-foreground flex items-center gap-2">
          <Utensils className="h-6 w-6 text-secondary" />
          Food & Dining
        </h1>

        <Tabs defaultValue="official" className="w-full">
          <TabsList className="w-full grid grid-cols-2 mb-6 h-auto p-1 bg-secondary/5 border border-border/40 backdrop-blur-sm rounded-xl">
            <TabsTrigger
              value="official"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold transition-all"
            >
              Official Meals
            </TabsTrigger>
            <TabsTrigger
              value="nearby"
              className="data-[state=active]:bg-primary data-[state=active]:text-primary-foreground py-2.5 rounded-lg font-semibold transition-all"
            >
              Nearby Places
            </TabsTrigger>
          </TabsList>

          <TabsContent value="official" className="space-y-3">
            <Card className="p-4 bg-orange-500/10 border-orange-500/20 backdrop-blur-sm">
              <h3 className="font-bold text-orange-700 mb-2 flex items-center gap-2">
                <AlertCircle className="h-4 w-4" /> Important Information
              </h3>
              <ul className="text-sm text-foreground/80 space-y-2 list-disc pl-4 text-justify">
                <li>
                  <strong>Provision:</strong> Boarding arrangements have been made on a payment
                  basis.
                </li>
                <li>
                  <strong>Tokens:</strong> Food tokens are to be obtained in advance at the venue.
                </li>
                <li>
                  <strong>Rates:</strong> Charges are fixed at Rs. 100/- for Breakfast, Rs. 150/-
                  for Lunch, and Rs. 100/- for Dinner (Cash only).
                </li>
              </ul>
            </Card>

            {officialMeals.map((meal) => (
              <Card
                key={meal.id || meal.name}
                className="glass-card p-4 transition-colors"
              >
                <div className="flex items-center justify-between mb-2">
                  <h3 className="font-bold text-foreground font-serif">
                    {meal.meal || meal.name}
                  </h3>
                </div>
                <div className="space-y-1 text-sm text-muted-foreground">
                  {meal.time && (
                    <div className="flex items-center gap-2">
                      <Clock className="h-4 w-4 text-primary" />
                      <span>{meal.time}</span>
                    </div>
                  )}
                  <div className="flex items-center gap-2">
                    <MapPin className="h-4 w-4 text-primary" />
                    <span>{meal.venue || meal.distance}</span>
                  </div>
                  {meal.cost && (
                    <div className="flex items-center gap-2 mt-2 pt-2 border-t border-border/40">
                      <span className="font-semibold text-primary">Cost: {meal.cost}</span>
                    </div>
                  )}
                </div>
              </Card>
            ))}
          </TabsContent>

          <TabsContent value="nearby" className="space-y-3">
            {nearbyPlaces.map((restaurant) => (
              <a
                key={restaurant.id}
                href={restaurant.mapLink || "https://maps.google.com"}
                target="_blank"
                rel="noopener noreferrer"
                className="block group"
              >
                <Card className="glass-card p-4 transition-colors">
                  <div className="flex items-start justify-between mb-2">
                    <div>
                      <h3 className="font-bold text-foreground font-serif transition-colors">
                        {restaurant.name}
                      </h3>
                      <p className="text-sm text-muted-foreground">{restaurant.cuisine}</p>
                    </div>
                    <span
                      className={`text-xs px-2 py-0.5 rounded-full border font-medium flex items-center gap-1 ${
                        restaurant.type === "Veg"
                          ? "bg-green-500/10 text-green-700 border-green-500/20"
                          : "bg-red-500/10 text-red-700 border-red-500/20"
                      }`}
                    >
                      <Leaf className="h-3 w-3" />
                      {restaurant.type}
                    </span>
                  </div>
                  <div className="flex items-center justify-between text-sm mt-3">
                    <div className="flex items-center gap-1 text-muted-foreground transition-colors">
                      <MapPin className="h-4 w-4 text-secondary" />
                      <span>{restaurant.distance}</span>
                    </div>
                    <div className="flex items-center gap-1 text-primary transition-colors font-medium bg-primary/5 px-3 py-1.5 rounded-md">
                      <Navigation className="h-4 w-4" />
                      <span>Open Map</span>
                    </div>
                  </div>
                </Card>
              </a>
            ))}
          </TabsContent>
        </Tabs>
      </div>
    </AppLayout>
  );
};

export default Food;

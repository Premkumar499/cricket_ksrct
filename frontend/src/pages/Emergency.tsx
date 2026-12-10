import AppLayout from "@/components/layout/AppLayout";
import { Card } from "@/components/ui/card";
import { Button } from "@/components/ui/button";
import { AlertTriangle, Phone, MapPin, Navigation, Building2, Info, Ambulance } from "lucide-react";


const localHospitals = [
  {
    name: "KSR Hospital",
    location: "Tiruchengodu",
    distance: "2 km",
    phone: "+91 98765 00030",
    available24x7: true,
    mapLink: "https://maps.app.goo.gl/hDDyTLg1BZkv26oq9",
    type: "Multi-Specialty Hospital",
  },
  {
    name: "Tiruchengode Government Hospital",
    location: "Tiruchengode",
    distance: "8.2 km",
    phone: "+91 98765 00050",
    available24x7: true,
    mapLink: "https://www.google.com/maps/search/?api=1&query=9VGV%2BHP2%2C+SH+86%2C+Kamalar%2C+Tiruchengode%2C+Tamil+Nadu+637211",
    type: "Government Hospital",
  },
  {
    name: "K.M.C.H Multi Speciality Hospital",
    location: "Erode",
    distance: "15 km",
    phone: "+91 97888 22223",
    available24x7: true,
    mapLink: "https://www.google.com/maps/search/?api=1&query=8PQ8%2BQC+Erode%2C+Tamil+Nadu",
    type: "Multi-Specialty Hospital",
  },
  {
    name: "Soorya Multispecialty Hospital",
    location: "Tiruchengode",
    distance: "3 km",
    phone: "+91 4288 252 520",
    available24x7: true,
    mapLink: "https://www.google.com/maps/search/?api=1&query=9VHV%2BCC+Tiruchengode%2C+Tamil+Nadu",
    type: "Multi-Specialty Hospital",
  },
  {
    name: "M.M. Hospital",
    location: "Namakkal",
    distance: "12 km",
    phone: "+91 96262 10000",
    available24x7: true,
    mapLink: "https://www.google.com/maps/search/?api=1&query=656H%2B33+Namakkal%2C+Tamil+Nadu",
    type: "Hospital",
  },
];

const ambulanceServices = [
  {
    name: "KSR Ambulance",
    phone: "+91 98765 00070",
    available24x7: true,
  },
  {
    name: "Local Ambulance",
    phone: "108",
    available24x7: true,
  },
];

const Emergency = () => {
  return (
    <AppLayout>
      <div className="p-4 space-y-4">
        <div className="flex items-center gap-2 mb-2">
          <AlertTriangle className="h-6 w-6 text-destructive" />
          <h1 className="text-2xl font-bold text-foreground">Emergency Help</h1>
        </div>

        <Card className="p-3.5 sm:p-5 bg-destructive text-destructive-foreground shadow-lg shadow-destructive/20 border-none rounded-xl">
          <p className="text-center mb-2.5 sm:mb-4 font-bold text-sm sm:text-lg">One-Tap Emergency Call</p>
          <Button
            size="default"
            className="w-full h-10 sm:h-11 bg-white text-destructive text-sm sm:text-lg font-black shadow-md"
            asChild
          >
            <a href="tel:+919876500010">
              <Phone className="h-4 w-4 sm:h-5 sm:w-5 mr-2 animate-pulse" />
              CALL EMERGENCY
            </a>
          </Button>
        </Card>

        {/* First Aid Notice */}
        <Card className="p-3 sm:p-4 bg-green-500/10 border-green-500/30 rounded-xl">
          <div className="flex items-start gap-2.5 sm:gap-3">
            <div className="w-8 h-8 sm:w-10 sm:h-10 bg-green-500 rounded-full flex items-center justify-center flex-shrink-0">
              <Info className="h-4 w-4 sm:h-5 sm:w-5 text-white" />
            </div>
            <div className="flex-1">
              <h3 className="font-bold text-xs sm:text-base text-green-700 dark:text-green-400 mb-0.5 sm:mb-1">First Aid Available</h3>
              <p className="text-[11px] sm:text-sm text-green-600 dark:text-green-300 leading-snug">
                Required first aid arrangements have been made at the respective venues.
              </p>
            </div>
          </div>
        </Card>

        {/* Ambulance Services Section */}
        <div className="mt-4 sm:mt-6">
          <div className="flex items-center gap-2 mb-2.5 sm:mb-3">
            <Ambulance className="h-4 w-4 sm:h-5 sm:w-5 text-destructive" />
            <h2 className="text-base sm:text-xl font-bold text-foreground">Ambulance Services</h2>
          </div>

          <div className="grid grid-cols-2 gap-2.5 sm:gap-3">
            {ambulanceServices.map((service) => (
              <Card key={service.name} className="glass-card p-2.5 sm:p-4 transition-all">
                <div className="flex flex-col sm:flex-row items-center gap-2 sm:gap-4 text-center sm:text-left">
                  <div className="w-9 h-9 sm:w-12 sm:h-12 bg-destructive rounded-full flex items-center justify-center shadow-sm text-white shrink-0">
                    <Ambulance className="h-4 w-4 sm:h-6 sm:w-6" />
                  </div>
                  <div className="flex-1 min-w-0">
                    <h3 className="font-bold text-xs sm:text-base text-foreground font-serif leading-tight">{service.name}</h3>
                    {service.available24x7 && (
                      <span className="text-[10px] sm:text-xs bg-green-500/10 text-green-600 dark:text-green-400 px-1.5 sm:px-2 py-0.5 sm:py-1 rounded-full font-semibold inline-block mt-1">
                        24/7 Available
                      </span>
                    )}
                  </div>
                  <Button
                    size="icon"
                    className="h-8 w-8 sm:h-12 sm:w-12 rounded-full bg-destructive text-white transition-colors shrink-0"
                    asChild
                  >
                    <a href={`tel:${service.phone}`}>
                      <Phone className="h-3.5 w-3.5 sm:h-5 sm:w-5" />
                    </a>
                  </Button>
                </div>
              </Card>
            ))}
          </div>
        </div>

        {/* Local Hospitals Section */}
        <div className="mt-4 sm:mt-6">
          <div className="flex items-center gap-2 mb-2.5 sm:mb-3">
            <Building2 className="h-4 w-4 sm:h-5 sm:w-5 text-primary" />
            <h2 className="text-base sm:text-xl font-bold text-foreground">Local Hospitals</h2>
          </div>

          <div className="grid grid-cols-2 gap-2.5 sm:gap-3">
            {localHospitals.map((hospital, index) => (
              <Card
                key={hospital.name}
                className={`glass-card p-2.5 sm:p-4 transition-all flex flex-col justify-between ${
                  index === localHospitals.length - 1 && localHospitals.length % 2 === 1
                    ? "col-span-2 mx-auto w-[calc(50%-0.3125rem)]"
                    : ""
                }`}
              >
                <div className="space-y-2 sm:space-y-3">
                  <div className="flex items-start justify-between">
                    <div className="flex-1 min-w-0">
                      <h3 className="font-bold text-xs sm:text-base text-foreground font-serif leading-tight">{hospital.name}</h3>
                      <p className="text-[10px] sm:text-sm text-muted-foreground mt-0.5 leading-tight">{hospital.type}</p>
                      <div className="flex flex-wrap items-center gap-1.5 sm:gap-4 mt-1.5 sm:mt-2">
                        <span className="text-[10px] sm:text-xs text-muted-foreground flex items-center gap-1">
                          <MapPin className="h-2.5 w-2.5 sm:h-3 sm:w-3 shrink-0" />
                          {hospital.location} • {hospital.distance}
                        </span>
                        {hospital.available24x7 && (
                          <span className="text-[10px] sm:text-xs bg-green-500/10 text-green-600 dark:text-green-400 px-1.5 sm:px-2 py-0.5 sm:py-1 rounded-full font-semibold">
                            24/7
                          </span>
                        )}
                      </div>
                    </div>
                  </div>

                  <div className="flex flex-col sm:flex-row gap-1.5 sm:gap-2">
                    <Button
                      size="sm"
                      className="w-full sm:flex-1 h-7 sm:h-9 text-[11px] sm:text-sm px-2 sm:px-3 bg-primary text-primary-foreground"
                      asChild
                    >
                      <a href={`tel:${hospital.phone}`}>
                        <Phone className="h-3 w-3 sm:h-4 sm:w-4 mr-1.5 sm:mr-2" />
                        Call Now
                      </a>
                    </Button>
                    <Button
                      size="sm"
                      variant="outline"
                      className="w-full sm:flex-1 h-7 sm:h-9 text-[11px] sm:text-sm px-2 sm:px-3 border-primary/20"
                      asChild
                    >
                      <a href={hospital.mapLink} target="_blank" rel="noopener noreferrer">
                        <Navigation className="h-3 w-3 sm:h-4 sm:w-4 mr-1.5 sm:mr-2" />
                        Directions
                      </a>
                    </Button>
                  </div>
                </div>
              </Card>
            ))}
          </div>
        </div>

        <Card className="glass-card p-5 bg-secondary/5">
          <h3 className="font-bold text-foreground mb-3 font-serif">Important Instructions</h3>
          <ul className="space-y-3 text-sm text-muted-foreground">
            <li className="flex items-start gap-2"><span className="text-primary font-bold">•</span> Stay calm and provide clear information</li>
            <li className="flex items-start gap-2"><span className="text-primary font-bold">•</span> Share your exact location when calling</li>
            <li className="flex items-start gap-2"><span className="text-primary font-bold">•</span> Follow instructions from emergency responders</li>
            <li className="flex items-start gap-2"><span className="text-primary font-bold">•</span> Keep this number saved: <span className="font-mono text-foreground font-semibold">+91 98765 00010</span></li>
          </ul>
        </Card>
      </div>
    </AppLayout>
  );
};

export default Emergency;

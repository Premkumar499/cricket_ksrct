export interface Team {
    id: string;
    name: string;
    shortName: string;
    logo: string; // Emoji or URL
    captain?: string;
    players?: string[];
    stats?: {
        played: number;
        won: number;
        lost: number;
        points: number;
        nrr: number;
    };
    manager?: string;
    coach?: string;
}

export interface Match {
    id: string;
    matchNumber: number;
    date: string; // ISO date
    time: string;
    teamA: string; // Team ID
    teamB: string; // Team ID
    venue: string;
    status: 'upcoming' | 'live' | 'completed';
    result?: string; // Text description
    winningTeam?: string; // Team ID
    playerOfMatch?: string; // Player Name
    scores?: {
        teamA: string;
        teamB: string;
    };
}

export interface PointEntry {
    teamId: string;
    played: number;
    won: number;
    lost: number;
    tied: number;
    nr: number; // No Result
    points: number;
    nrr: number;
}

export const TEAMS: Team[] = [
    { id: 't1', name: 'VTU, BELGAM', shortName: 'VB', logo: '🏏' }, // Pool A
    { id: 't2', name: 'CENTRAL UNIVERSITY OF TAMIL NADU', shortName: 'CUTN', logo: '🏏' }, // Pool A
    { id: 't3', name: 'MALLA REDDY UNIVERSITY', shortName: 'MRU', logo: '🏏' }, // Pool A
    { id: 't4', name: 'SREE SHANKARACHARYA UNIVERSITY OF SANSKRIT', shortName: 'SSUS', logo: '🏏' }, // Pool A
    { id: 't5', name: 'MANDYA UNIVERSITY KARNATAKA', shortName: 'MUK', logo: '🏏' }, // Pool A
    { id: 't6', name: 'ANNAMALAI UNIVERSITY', shortName: 'AU', logo: '🏏' }, // Pool A
    { id: 't7', name: 'CENTRAL UNIVERSITY OF ANDHRA PRADESH', shortName: 'CUAP', logo: '🏏' }, // Pool A
    { id: 't8', name: 'GARDEN CITY UNIVERSITY', shortName: 'GCU', logo: '🏏' }, // Pool A
    { id: 't9', name: 'GANDHI INSTITUTE OF TECHNOLOGY AND MANAGEMENT(GITAM)', shortName: 'GITM', logo: '🏏' }, // Pool A
    { id: 't10', name: 'PERIYAR MANIAMMAI INSTITUTE OF SCIENCE & TECHNOLOGY', shortName: 'PMIS', logo: '🏏' }, // Pool A
    { id: 't11', name: 'MAHATMA GANDHI UNIVERSITY, KOTTAYAM', shortName: 'MGUK', logo: '🏏' }, // Pool A
    { id: 't12', name: 'BENGALURU NORTH UNIVERSITY', shortName: 'BNU', logo: '🏏' }, // Pool A
    { id: 't13', name: 'BAGALKOT UNIVERSITY', shortName: 'BU', logo: '🏏' }, // Pool A
    { id: 't14', name: 'THE APOLLO UNIVERSITY, ANDHRA PRADESH', shortName: 'AUAP', logo: '🏏' }, // Pool A
    { id: 't15', name: 'BANGALORE UNIVERSITY', shortName: 'BU', logo: '🏏' }, // Pool A
    { id: 't16', name: 'KLE TECHNOLOGICAL UNIVERSITY', shortName: 'KTU', logo: '🏏' }, // Pool A
    { id: 't17', name: 'SRI VENKATESWARA UNIVERSITY', shortName: 'SVU', logo: '🏏' }, // Pool A
    { id: 't18', name: 'KRISTU JAYANTI (DEEMED TO BE UNIVERSITY)', shortName: 'KJ', logo: '🏏' }, // Pool A
    { id: 't19', name: 'S R M INSTITUTE OF SCIENCE & TECHNOLOGY,TN', shortName: 'SRMI', logo: '🏏' }, // Pool A
    { id: 't20', name: 'PES UNIVERSITY', shortName: 'PU', logo: '🏏' }, // Pool A
    { id: 't21', name: 'KISHKINDA UNIVERSITY, KARNATAKA', shortName: 'KUK', logo: '🏏' }, // Pool A
    { id: 't22', name: 'CENTRAL UNIVERSITY OF KARNATAKA', shortName: 'CUK', logo: '🏏' }, // Pool A
    { id: 't23', name: 'DAVANGERE UNIVERSITY', shortName: 'DU', logo: '🏏' }, // Pool A
    { id: 't24', name: 'DR. NTR UNIVERSITY OF HEALTH SCIENCES', shortName: 'DNUH', logo: '🏏' }, // Pool A
    { id: 't25', name: 'SATAVAHANA UNIVERSITY', shortName: 'SU', logo: '🏏' }, // Pool A
    { id: 't26', name: 'KOPPAL UNIVERSITY', shortName: 'KU', logo: '🏏' }, // Pool A
    { id: 't27', name: 'ANURAG UNIVERSITY', shortName: 'AU', logo: '🏏' }, // Pool A
    { id: 't28', name: 'B S ABDUR RAHMAN CRESCENT INSTITUTE OF SCIENCE & TECH', shortName: 'BSAR', logo: '🏏' }, // Pool A
    { id: 't29', name: 'MAHATMA GANDHI UNIVERSITY, TELANGANA', shortName: 'MGUT', logo: '🏏' }, // Pool A
    { id: 't30', name: 'DAYANANDA SAGAR UNIVERSITY', shortName: 'DSU', logo: '🏏' }, // Pool A
    { id: 't31', name: 'UNIVERSITY OF HYDERABAD', shortName: 'UH', logo: '🏏' }, // Pool A
    { id: 't32', name: 'VIJAYANAGARA SRI KRISHNADEVARAYA UNIVERSITY', shortName: 'VSKU', logo: '🏏' }, // Pool A
    { id: 't33', name: 'SR UNIVERSITY, WARANGAL', shortName: 'SUW', logo: '🏏' }, // Pool A
    { id: 't34', name: 'THIRUVALLUVAR UNIVERSITY', shortName: 'TU', logo: '🏏' }, // Pool A
    { id: 't35', name: 'NATIONAL INSTITUTE OF FOOD TECHNOLOGY', shortName: 'NIFT', logo: '🏏' }, // Pool A
    { id: 't36', name: 'ST PETER’S INSTITUTE OF HIGHER EDUCATION AND RESEARCH', shortName: 'SPIH', logo: '🏏' }, // Pool A
    { id: 't37', name: 'SRI KRISHNADEVARAYA UNIVERSITY', shortName: 'SKU', logo: '🏏' }, // Pool B
    { id: 't38', name: 'CHETTINAD ACADEMY OF RESEARCH & EDUCATION', shortName: 'CARE', logo: '🏏' }, // Pool B
    { id: 't39', name: 'MOHAN BABU UNIVERSITY', shortName: 'MBU', logo: '🏏' }, // Pool B
    { id: 't40', name: 'CENTURION UNIVERSITY OF TECH & MANAGEMENT', shortName: 'CUTM', logo: '🏏' }, // Pool B
    { id: 't41', name: 'JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY , ANANTAPUR', shortName: 'JNTU', logo: '🏏' }, // Pool B
    { id: 't42', name: 'ACHARYA NAGARJUNA UNIVERSITY', shortName: 'ANU', logo: '🏏' }, // Pool B
    { id: 't43', name: 'CENTRAL UNIVERSITY OF KERALA', shortName: 'CUK', logo: '🏏' }, // Pool B
    { id: 't44', name: 'SRI CHANDRASEKHARENDRA SARASWATHI VISWA MAHAVIDYALAYA', shortName: 'SCSV', logo: '🏏' }, // Pool B
    { id: 't45', name: 'KUVEMPU UNIVERSITY', shortName: 'KU', logo: '🏏' }, // Pool B
    { id: 't46', name: 'KAKATIYA UNIVERSITY', shortName: 'KU', logo: '🏏' }, // Pool B
    { id: 't47', name: 'JSS ACADEMY OF HIGHER EDUCATION & RESEARCH', shortName: 'JAHE', logo: '🏏' }, // Pool B
    { id: 't48', name: 'JSS SCIENCE AND TECHNOLOGY UNIVERSITY', shortName: 'JSTU', logo: '🏏' }, // Pool B
    { id: 't49', name: 'TUMKUR UNIVERSITY', shortName: 'TU', logo: '🏏' }, // Pool B
    { id: 't50', name: 'MADURAI KAMARAJ UNIVERSITY', shortName: 'MKU', logo: '🏏' }, // Pool B
    { id: 't51', name: 'ANDHRA UNIVERSITY', shortName: 'AU', logo: '🏏' }, // Pool B
    { id: 't52', name: 'UNIVERSITY OF MADRAS', shortName: 'UM', logo: '🏏' }, // Pool B
    { id: 't53', name: 'VIT-AP UNIVERSITY', shortName: 'VAU', logo: '🏏' }, // Pool B
    { id: 't54', name: 'JAIN (DEEMED TO BE UNIVERSITY)', shortName: 'J', logo: '🏏' }, // Pool B
    { id: 't55', name: 'JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY, KAKINADA', shortName: 'JNTU', logo: '🏏' }, // Pool B
    { id: 't56', name: 'SHIV NADAR UNIVERSITY, CHENNAI', shortName: 'SNUC', logo: '🏏' }, // Pool B
    { id: 't57', name: 'KARNATAKA STATE LAW UNIVERSITY', shortName: 'KSLU', logo: '🏏' }, // Pool B
    { id: 't58', name: 'JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY, HYDERABAD', shortName: 'JNTU', logo: '🏏' }, // Pool B
    { id: 't59', name: 'ALAGAPPA UNIVERSITY', shortName: 'AU', logo: '🏏' }, // Pool B
    { id: 't60', name: 'DR. MANMOHAN SINGH BENGALURU CITY UNIVERSITY', shortName: 'DMSB', logo: '🏏' }, // Pool B
    { id: 't61', name: 'HASSAN UNIVERSITY', shortName: 'HU', logo: '🏏' }, // Pool B
    { id: 't62', name: 'RAJIV GANDHI UNIVERSITY OF HEALTH SCIENCES', shortName: 'RGUH', logo: '🏏' }, // Pool B
    { id: 't63', name: 'KANNUR UNIVERSITY', shortName: 'KU', logo: '🏏' }, // Pool B
    { id: 't64', name: 'KITTURU RANI CHANNAMMA UNIVERSITY', shortName: 'KRCU', logo: '🏏' }, // Pool B
    { id: 't65', name: 'DR B R AMBEDKAR UNIVERSITY, SRIKAKULAM', shortName: 'DBRA', logo: '🏏' }, // Pool B
    { id: 't66', name: 'HINDUSTAN INSTITUTE OF TECHNOLOGY & SCIENCE', shortName: 'HITS', logo: '🏏' }, // Pool B
    { id: 't67', name: 'VELLORE INSTITUTE OF TECHNOLOGY, VELLORE', shortName: 'VITV', logo: '🏏' }, // Pool B
    { id: 't68', name: 'KRISHNA UNIVERSITY', shortName: 'KU', logo: '🏏' }, // Pool B
    { id: 't69', name: 'MADANAPALLE INSTITUTE OF TECHNOLOGY & SCIENCE', shortName: 'MITS', logo: '🏏' }, // Pool B
    { id: 't70', name: 'ST ALOYSIUS (DEEMED TO BE UNIVERSITY)', shortName: 'SA', logo: '🏏' }, // Pool B
    { id: 't71', name: 'REVA UNIVERSITY', shortName: 'RU', logo: '🏏' }, // Pool B
    { id: 't72', name: 'ANNA UNIVERSITY, CHENNAI', shortName: 'AUC', logo: '🏏' }, // Pool C
    { id: 't73', name: 'JEPPIAAR UNIVERSITY', shortName: 'JU', logo: '🏏' }, // Pool C
    { id: 't74', name: 'KERALA AGRICULTURAL UNIVERSITY', shortName: 'KAU', logo: '🏏' }, // Pool C
    { id: 't75', name: 'A P J ABDUL KALAM TECHNOLOGICAL UNIVERSITY', shortName: 'APJA', logo: '🏏' }, // Pool C
    { id: 't76', name: 'CHANAKYA UNIVERSITY', shortName: 'CU', logo: '🏏' }, // Pool C
    { id: 't77', name: 'VIKRAMA SIMHAPURI UNIVERSITY', shortName: 'VSU', logo: '🏏' }, // Pool C
    { id: 't78', name: 'SRI VENKATESWARA INSTITUTE OF MEDICAL SCIENCES UNIVERSITY', shortName: 'SVIM', logo: '🏏' }, // Pool C
    { id: 't79', name: 'VEL TECH DR. RANGARAJAN & DR. SAGUNTHALA R&D INST OF SCIENCE & TECH', shortName: 'VTDR', logo: '🏏' }, // Pool C
    { id: 't80', name: 'PRESIDENCY UNIVERSITY', shortName: 'PU', logo: '🏏' }, // Pool C
    { id: 't81', name: 'NITTE (DEEMED TO BE UNIVERSITY)', shortName: 'N', logo: '🏏' }, // Pool C
    { id: 't82', name: 'KERALA UNIVERSITY OF FISHERIES AND OCEAN STUDIES', shortName: 'KUFO', logo: '🏏' }, // Pool C
    { id: 't83', name: 'UNIVERSITY OF AGRICULTURAL SCIENCES, DHARWAD', shortName: 'UASD', logo: '🏏' }, // Pool C
    { id: 't84', name: 'CLUSTER UNIVERSITY, AP', shortName: 'CUA', logo: '🏏' }, // Pool C
    { id: 't85', name: 'UNIVERSITY OF AGRICULTURAL SCIENCES, BANGALORE', shortName: 'UASB', logo: '🏏' }, // Pool C
    { id: 't86', name: 'UNIVERSITY OF MYSORE', shortName: 'UM', logo: '🏏' }, // Pool C
    { id: 't87', name: 'ST. JOSEPH\'S UNIVERSITY, KARNATAKA', shortName: 'SJUK', logo: '🏏' }, // Pool C
    { id: 't88', name: 'SATHYABAMA INSTITUTE OF SCIENCE & TECHNOLOGY', shortName: 'SIST', logo: '🏏' }, // Pool C
    { id: 't89', name: 'ALLIANCE UNIVERSITY', shortName: 'AU', logo: '🏏' }, // Pool C
    { id: 't90', name: 'RAMAKRISHNA MISSION VIVEKANANDA EDUCATIONAL AND RESEARCH INST', shortName: 'RMVE', logo: '🏏' }, // Pool C
    { id: 't91', name: 'GODAVARI GLOBAL UNIVERSITY, AP', shortName: 'GGUA', logo: '🏏' }, // Pool C
    { id: 't92', name: 'COCHIN UNIVERSITY OF SCIENCE & TECHNOLOGY', shortName: 'CUST', logo: '🏏' }, // Pool C
    { id: 't93', name: 'VELS INSTITUTE OF SCIENCE', shortName: 'VIS', logo: '🏏' }, // Pool C
    { id: 't94', name: 'MANONMANIAM SUNDARANAR UNIVERSITY', shortName: 'MSU', logo: '🏏' }, // Pool C
    { id: 't95', name: 'DHANALAKSHMI SRINIVASAN UNIVERSITY', shortName: 'DSU', logo: '🏏' }, // Pool C
    { id: 't96', name: 'BHARATHIDASAN UNIVERSITY', shortName: 'BU', logo: '🏏' }, // Pool C
    { id: 't97', name: 'AMRITA VISHWA VIDYAPEETHAM', shortName: 'AVV', logo: '🏏' }, // Pool C
    { id: 't98', name: 'UNIVERSITY OF KERALA', shortName: 'UK', logo: '🏏' }, // Pool C
    { id: 't99', name: 'KALASALINGAM ACADEMY OF RESEARCH & EDUCATION', shortName: 'KARE', logo: '🏏' }, // Pool C
    { id: 't100', name: 'ADIKAVI SRI MAHARSHI VALMIKI UNIVERSITY', shortName: 'ASMV', logo: '🏏' }, // Pool C
    { id: 't101', name: 'VIGNAN’S DEEMED TO BE UNIVERSITY', shortName: 'VDBU', logo: '🏏' }, // Pool C
    { id: 't102', name: 'RAYALASEEMA UNIVERSITY', shortName: 'RU', logo: '🏏' }, // Pool C
    { id: 't103', name: 'BHARATHIAR UNIVERSITY', shortName: 'BU', logo: '🏏' }, // Pool C
    { id: 't104', name: 'ST. JOSEPH UNIVERSITY', shortName: 'SJU', logo: '🏏' }, // Pool C
    { id: 't105', name: 'KARNATAK UNIVERSITY DHARWAD', shortName: 'KUD', logo: '🏏' }, // Pool C
    { id: 't106', name: 'SRI RAMACHANDRA INSTITUTE OF HIGHER EDUCATION AND RESEARCH', shortName: 'SRIH', logo: '🏏' }, // Pool C
    { id: 't107', name: 'TAMIL NADU PHYSICAL EDUCATION AND SPORTS UNIVERSITY', shortName: 'TNPE', logo: '🏏' }, // Pool C
    { id: 't108', name: 'CHRIST (DEEMED TO BE UNIVERSITY)', shortName: 'C', logo: '🏏' }, // Pool D
    { id: 't109', name: 'TELANGANA UNIVERSITY', shortName: 'TU', logo: '🏏' }, // Pool D
    { id: 't110', name: 'PERIYAR UNIVERSITY', shortName: 'PU', logo: '🏏' }, // Pool D
    { id: 't111', name: 'CMR UNIVERSITY', shortName: 'CU', logo: '🏏' }, // Pool D
    { id: 't112', name: 'GURU NANAK UNIVERSITY', shortName: 'GNU', logo: '🏏' }, // Pool D
    { id: 't113', name: 'KARUNYA INSTITUTE OF TECHNOLOGY & SCIENCES', shortName: 'KITS', logo: '🏏' }, // Pool D
    { id: 't114', name: 'SASTRA DEEMED UNIVERSITY', shortName: 'SDU', logo: '🏏' }, // Pool D
    { id: 't115', name: 'DR M G R EDUCATIONAL AND RESEARCH INSTITUTE', shortName: 'DMGR', logo: '🏏' }, // Pool D
    { id: 't116', name: 'MANGALORE UNIVERSITY', shortName: 'MU', logo: '🏏' }, // Pool D
    { id: 't117', name: 'UNIVERSITY OF CALICUT', shortName: 'UC', logo: '🏏' }, // Pool D
    { id: 't118', name: 'SAVEETHA INSTITUTE OF MEDICAL &TECHNICAL SCIENCES', shortName: 'SIMT', logo: '🏏' }, // Pool D
    { id: 't119', name: 'K L UNIVERSITY', shortName: 'KLU', logo: '🏏' }, // Pool D
    { id: 't120', name: 'JAWAHARLAL NEHRU TECHNOLOGICAL UNIVERSITY GURAJADA VIZIANAGARAM', shortName: 'JNTU', logo: '🏏' }, // Pool D
    { id: 't121', name: 'PONDICHERRY UNIVERSITY', shortName: 'PU', logo: '🏏' }, // Pool D
    { id: 't122', name: 'MANIPAL ACADEMY OF HIGHER EDUCATION', shortName: 'MAHE', logo: '🏏' }, // Pool D
    { id: 't123', name: 'CHAITANYA UNIVERSITY', shortName: 'CU', logo: '🏏' }, // Pool D
    { id: 't124', name: 'SHRI DHARMASTHALA MANJUNATHESHWARA UNIVERSITY', shortName: 'SDMU', logo: '🏏' }, // Pool D
    { id: 't125', name: 'KARPAGAM ACADEMY OF HIGHER', shortName: 'KAH', logo: '🏏' }, // Pool D
    { id: 't126', name: 'THE TAMIL NADU DR. AMBEDKAR LAW UNIVERSITY', shortName: 'TNDA', logo: '🏏' }, // Pool D
    { id: 't127', name: 'ADITYA UNIVERSITY', shortName: 'AU', logo: '🏏' }, // Pool D
    { id: 't128', name: 'SIDDHARTHA ACADEMY OF HIGHER EDUCATION', shortName: 'SAHE', logo: '🏏' }, // Pool D
    { id: 't129', name: 'TAKSHASHILA UNIVERSITY, TAMIL NADU', shortName: 'TUTN', logo: '🏏' }, // Pool D
    { id: 't130', name: 'RAJIV GANDHI UNIVERSITY OF KNOWLEDGE TECHNOLOGIES', shortName: 'RGUK', logo: '🏏' }, // Pool D
    { id: 't131', name: 'RV UNIVERSITY', shortName: 'RU', logo: '🏏' }, // Pool D
    { id: 't132', name: 'S R M UNIVERSITY - AP', shortName: 'SRMU', logo: '🏏' }, // Pool D
    { id: 't133', name: 'ACADEMY OF MARITIME EDUCATION AND TRAINING', shortName: 'AMET', logo: '🏏' }, // Pool D
    { id: 't134', name: 'CHINMAYA VISHWAVIDYAPEETH', shortName: 'CV', logo: '🏏' }, // Pool D
    { id: 't135', name: 'MAULANA AZAD NATIONAL URDU UNIVERSITY', shortName: 'MANU', logo: '🏏' }, // Pool D
    { id: 't136', name: 'VINAYAKA MISSION’S RESEARCH FOUNDATION', shortName: 'VMRF', logo: '🏏' }, // Pool D
    { id: 't137', name: 'KSNUAHS, KARNATAKA', shortName: 'KK', logo: '🏏' }, // Pool D
    { id: 't138', name: 'GULBARGA UNIVERSITY', shortName: 'GU', logo: '🏏' }, // Pool D
    { id: 't139', name: 'PALAMURU UNIVERSITY', shortName: 'PU', logo: '🏏' }, // Pool D
    { id: 't140', name: 'ADIKAVI NANNAYA UNIVERSITY', shortName: 'ANU', logo: '🏏' }, // Pool D
    { id: 't141', name: 'SAPTHAGIRI NPS UNIVERSITY', shortName: 'SNU', logo: '🏏' }, // Pool D
    { id: 't142', name: 'OSMANIA UNIVERSITY', shortName: 'OU', logo: '🏏' }, // Pool D
];

export const MATCHES: Match[] = [
    {
        id: 'm1',
        matchNumber: 1,
        date: '2027-01-22',
        time: '09:00 AM',
        teamA: 't1',
        teamB: 't2',
        venue: 'KSRCT Main Ground',
        status: 'upcoming',
    },
    {
        id: 'm2',
        matchNumber: 2,
        date: '2027-01-22',
        time: '01:30 PM',
        teamA: 't3',
        teamB: 't4',
        venue: 'KSRCT Ground B',
        status: 'upcoming',
    },
    {
        id: 'm3',
        matchNumber: 3,
        date: '2027-01-23',
        time: '09:00 AM',
        teamA: 't2',
        teamB: 't5',
        venue: 'KSRCT Main Ground',
        status: 'upcoming',
    },
];

export const POINTS_TABLE: PointEntry[] = [
    { teamId: 't1', played: 0, won: 0, lost: 0, tied: 0, nr: 0, points: 0, nrr: 0.000 },
    { teamId: 't2', played: 0, won: 0, lost: 0, tied: 0, nr: 0, points: 0, nrr: 0.000 },
    { teamId: 't3', played: 0, won: 0, lost: 0, tied: 0, nr: 0, points: 0, nrr: 0.000 },
    { teamId: 't4', played: 0, won: 0, lost: 0, tied: 0, nr: 0, points: 0, nrr: 0.000 },
    { teamId: 't5', played: 0, won: 0, lost: 0, tied: 0, nr: 0, points: 0, nrr: 0.000 },
];

export const VENUES = [
    {
        id: 'v1',
        name: 'KSRCT Main Ground',
        address: 'K.S. Rangasamy College of Technology, Tiruchengode',
        mapLink: 'https://maps.app.goo.gl/Kxvau1DtZkwpvsa89',
        image: 'https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=800&q=80',
        facilities: ['Dressing Rooms', 'Practice Nets', 'Pavilion'],
        rules: ['Report 30 mins before match', 'White dress code mandatory']
    },
    {
        id: 'v2',
        name: 'KSRCT Ground B',
        address: 'Behind Main Block, KSRCT',
        mapLink: 'https://maps.app.goo.gl/Spx2XMAie7bgPTmZ7',
        image: 'https://images.unsplash.com/photo-1587280501635-68a6e82cd7db?w=800&q=80',
        facilities: ['Restrooms', 'Water Dispenser'],
        rules: ['No spiked shoes allowed']
    }
];

export const ACCOMMODATION = [
    {
        id: 'a5',
        name: 'Tanjore House',
        type: 'Managers Accommodation',
        address: 'VIP Guest Complex, KSRCT',
        distance: "Adjacent to Principal's Bungalow",
        facilities: ['AC Rooms', 'TV', 'attached Bath', 'Wi-Fi'],
        contact: 'Reception: 9876543214'
    },
    {
        id: 'a1',
        name: 'Trichy House',
        type: 'Players Accommodation',
        address: 'K.S. Rangasamy College of Technology Campus',
        distance: 'Near Synthetic Track',
        facilities: ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"],
        contact: 'Warden: 9876543210'
    },
    {
        id: 'a2',
        name: 'Madurai House',
        type: 'Players Accommodation',
        address: 'K.S. Rangasamy College of Technology Campus',
        distance: 'Near Main Pharmacy Block',
        facilities: ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"],
        contact: 'Warden: 9876543211'
    },
    {
        id: 'a3',
        name: 'Nilgiri House',
        type: 'Players Accommodation',
        address: 'K.S. Rangasamy College of Technology Campus',
        distance: 'Opposite to MBA Block',
        facilities: ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"],
        contact: 'Warden: 9876543212'
    },
    {
        id: 'a4',
        name: 'Teachers House',
        type: 'Players Accommodation',
        address: 'Staff Quarters, KSRCT Campus',
        distance: 'Behind Main Admin Block',
        facilities: ["Wi-Fi", "Attached Bathroom", "Hot Water", "Common Room"],
        contact: 'In-charge: 9876543213'
    }
];

export const FOOD_SPOTS = [
    {
        id: 'f1',
        name: 'College Cafeteria',
        type: 'Canteen',
        cuisine: 'South Indian, Snacks',
        rating: 4.5,
        distance: 'On Campus'
    },
    {
        id: 'f2',
        name: 'Saravana Bhavan',
        type: 'Restaurant',
        cuisine: 'Pure Veg',
        rating: 4.2,
        distance: '3km away'
    }
];

export const TRANSPORT = [
    {
        id: 'tr1',
        route: 'Hostel to Ground',
        mode: 'College Bus',
        timings: ['07:30 AM', '08:30 AM', '04:30 PM'],
        contact: 'Transport In-charge: 9988776655'
    },
    {
        id: 'tr2',
        route: 'Railway Station to Campus',
        mode: 'Van',
        timings: ['On Arrival (Pre-booking needed)'],
        contact: 'Driver: 8877665544'
    }
];

export const CONTACTS = [
    {
        category: 'Organizing Committee',
        members: [
            { name: 'Dr. M. Venkatesan', role: 'Sports Secretary', phone: '9944556677' },
            { name: 'Mr. K. Palanisamy', role: 'Event Coordinator', phone: '8877665544' }
        ]
    },
    {
        category: 'Emergency',
        members: [
            { name: 'Ambulance', role: 'Medical', phone: '108' },
            { name: 'Campus Security', role: 'Security', phone: '04288-274741' },
            { name: 'Women Helpline', role: 'Safety', phone: '1091' }
        ]
    }
];

export const GALLERY_IMAGES = [
    { id: 'g1', src: 'https://images.unsplash.com/photo-1531415074968-036ba1b575da?w=800&q=80', caption: 'Opening Ceremony' },
    { id: 'g2', src: 'https://images.unsplash.com/photo-1624526267942-ab0ff8a3e972?w=800&q=80', caption: 'Match Day 1' },
    { id: 'g3', src: 'https://images.unsplash.com/photo-1593341646782-e0b495cffd32?w=800&q=80', caption: 'Prize Distribution' },
    { id: 'g4', src: 'https://images.unsplash.com/photo-1540747913346-19e32dc3e97e?w=800&q=80', caption: 'Team Captains' },
];

export const RULES = [
    'All matches will be played as per ICC T20 rules.',
    'Teams must report to the ground 45 minutes before the scheduled start.',
    'Umpire decision is final and binding.',
    'Strict disciplinary action against misconduct.',
    'Teams must carry their own kit bags and first aid.'
];

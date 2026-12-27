package gofakeit4cj

// Address-related data tables. Adapted from brianvoe/gofakeit (MIT License).

let CITIES: Array<String> = [
    "New York", "Los Angeles", "Chicago", "Houston", "Phoenix", "Philadelphia", "San Antonio", "San Diego",
    "Dallas", "San Jose", "Austin", "Jacksonville", "Fort Worth", "Columbus", "Charlotte", "San Francisco",
    "Indianapolis", "Seattle", "Denver", "Washington", "Boston", "Atlanta", "Miami", "Portland",
    "Las Vegas", "Detroit", "Memphis", "Louisville", "Baltimore", "Milwaukee", "Albuquerque", "Tucson",
    "Sacramento", "Kansas City", "Mesa", "Omaha", "Pittsburgh", "St. Louis", "Cincinnati", "Orlando"
]

let STATES: Array<String> = [
    "Alabama", "Alaska", "Arizona", "Arkansas", "California", "Colorado", "Connecticut", "Delaware",
    "Florida", "Georgia", "Hawaii", "Idaho", "Illinois", "Indiana", "Iowa", "Kansas",
    "Kentucky", "Louisiana", "Maine", "Maryland", "Massachusetts", "Michigan", "Minnesota", "Mississippi",
    "Missouri", "Montana", "Nebraska", "Nevada", "New Hampshire", "New Jersey", "New Mexico", "New York"
]

let STATE_ABBRS: Array<String> = [
    "AL", "AK", "AZ", "AR", "CA", "CO", "CT", "DE",
    "FL", "GA", "HI", "ID", "IL", "IN", "IA", "KS",
    "KY", "LA", "ME", "MD", "MA", "MI", "MN", "MS",
    "MO", "MT", "NE", "NV", "NH", "NJ", "NM", "NY"
]

let STREET_PREFIXES: Array<String> = ["North", "East", "West", "South", "New", "Lake", "Port"]
let STREET_SUFFIXES: Array<String> = [
    "Street", "Avenue", "Boulevard", "Lane", "Road", "Drive", "Court", "Place",
    "Way", "Terrace", "Circle", "Parkway", "Trail", "Highway", "Loop", "Alley",
    "Crossing", "Square"
]
let STREET_NAMES: Array<String> = [
    "Oak", "Maple", "Cedar", "Pine", "Elm", "Washington", "Lake", "Hill",
    "Church", "Main", "High", "Park", "Walnut", "Spring", "Ridge", "Cherry",
    "Center", "River", "Willow", "Sunset", "Meadow", "Forest", "Highland", "Liberty",
    "Union", "Adams", "Jefferson", "Madison", "Monroe", "Jackson", "Franklin", "Lincoln",
    "Hamilton", "Clinton", "Arlington", "Cambridge", "Oxford", "Shelby", "Bay", "Creek"
]

let COUNTRIES: Array<String> = [
    "China", "United States", "India", "Brazil", "Russia", "Japan", "Germany", "France",
    "United Kingdom", "Italy", "Canada", "Australia", "South Korea", "Spain", "Mexico", "Indonesia",
    "Netherlands", "Saudi Arabia", "Turkey", "Switzerland", "Poland", "Sweden", "Belgium", "Argentina",
    "Norway", "Austria", "United Arab Emirates", "Israel", "Ireland", "Singapore", "New Zealand", "Thailand",
    "Vietnam", "Malaysia", "Philippines", "South Africa", "Egypt", "Nigeria", "Kenya", "Chile"
]

let COUNTRY_CODES: Array<String> = [
    "CN", "US", "IN", "BR", "RU", "JP", "DE", "FR",
    "GB", "IT", "CA", "AU", "KR", "ES", "MX", "ID",
    "NL", "SA", "TR", "CH", "PL", "SE", "BE", "AR",
    "NO", "AT", "AE", "IL", "IE", "SG", "NZ", "TH",
    "VN", "MY", "PH", "ZA", "EG", "NG", "KE", "CL"
]

let TIMEZONES: Array<String> = [
    "America/New_York", "America/Chicago", "America/Denver", "America/Los_Angeles", "America/Sao_Paulo",
    "Europe/London", "Europe/Paris", "Europe/Berlin", "Europe/Moscow", "Africa/Cairo",
    "Asia/Dubai", "Asia/Kolkata", "Asia/Shanghai", "Asia/Tokyo", "Asia/Seoul",
    "Asia/Singapore", "Australia/Sydney", "Pacific/Auckland"
]

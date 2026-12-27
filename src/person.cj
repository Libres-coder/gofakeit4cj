package gofakeit4cj

extend Faker {
    /// Returns a random male first name.
    public func firstNameMale(): String {
        return FIRST_NAMES_MALE[nextIndex(FIRST_NAMES_MALE.size)]
    }

    /// Returns a random female first name.
    public func firstNameFemale(): String {
        return FIRST_NAMES_FEMALE[nextIndex(FIRST_NAMES_FEMALE.size)]
    }

    /// Returns a random first name (either male or female).
    public func firstName(): String {
        if (bool()) {
            return firstNameMale()
        }
        return firstNameFemale()
    }

    /// Returns a random last name.
    public func lastName(): String {
        return LAST_NAMES[nextIndex(LAST_NAMES.size)]
    }

    /// Returns a random male full name.
    public func nameMale(): String {
        return "${firstNameMale()} ${lastName()}"
    }

    /// Returns a random female full name.
    public func nameFemale(): String {
        return "${firstNameFemale()} ${lastName()}"
    }

    /// Returns a random full name.
    public func name(): String {
        if (bool()) {
            return nameMale()
        }
        return nameFemale()
    }

    /// Returns a random name prefix, e.g. "Dr.".
    public func namePrefix(): String {
        return NAME_PREFIXES[nextIndex(NAME_PREFIXES.size)]
    }

    /// Returns a random name suffix, e.g. "Jr.".
    public func nameSuffix(): String {
        return NAME_SUFFIXES[nextIndex(NAME_SUFFIXES.size)]
    }

    /// Returns a random job descriptor, e.g. "Senior".
    public func jobDescriptor(): String {
        return JOB_DESCRIPTORS[nextIndex(JOB_DESCRIPTORS.size)]
    }

    /// Returns a random job level, e.g. "Solutions".
    public func jobLevel(): String {
        return JOB_LEVELS[nextIndex(JOB_LEVELS.size)]
    }

    /// Returns a random job title, e.g. "Engineer".
    public func jobTitle(): String {
        return JOB_TITLES[nextIndex(JOB_TITLES.size)]
    }

    /// Returns a random job name such as "Senior Solutions Engineer".
    public func job(): String {
        return "${jobDescriptor()} ${jobLevel()} ${jobTitle()}"
    }

    /// Returns a random hobby.
    public func hobby(): String {
        return HOBBIES[nextIndex(HOBBIES.size)]
    }
}

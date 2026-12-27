package gofakeit4cj

extend Faker {
    /// Returns one random lorem ipsum word.
    public func word(): String {
        return LOREM_WORDS[nextIndex(LOREM_WORDS.size)]
    }

    /// Returns a sentence of [wordCount] lorem ipsum words (default 8).
    public func sentence(wordCount!: Int64 = 8): String {
        if (wordCount <= 0) {
            return ""
        }
        let sb = StringBuilder()
        for (i in 0..wordCount) {
            let w = word()
            if (i == 0) {
                sb.append(capitalize(w))
            } else {
                sb.append(" ")
                sb.append(w)
            }
        }
        sb.append(".")
        return sb.toString()
    }

    /// Returns a paragraph made of [paragraphCount] sentences... i.e. [sentenceCount]
    /// sentences per paragraph, each with [wordCount] words.
    public func paragraph(paragraphCount!: Int64 = 3, sentenceCount!: Int64 = 4, wordCount!: Int64 = 8): String {
        let sb = StringBuilder()
        for (p in 0..paragraphCount) {
            if (p > 0) {
                sb.append(" ")
            }
            for (s in 0..sentenceCount) {
                if (s > 0) {
                    sb.append(" ")
                }
                sb.append(sentence(wordCount: wordCount))
            }
        }
        return sb.toString()
    }

    /// Returns a random question.
    public func question(): String {
        return LOREM_QUESTIONS[nextIndex(LOREM_QUESTIONS.size)]
    }

    /// Returns a random programming quote.
    public func quoteText(): String {
        return LOREM_QUOTES[nextIndex(LOREM_QUOTES.size)]
    }
}

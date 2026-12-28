package gofakeit4cj

import std.collection.HashMap

// Upstream template.go `templateEmail`; the Go raw string is replaced by a
// Cangjie multiline string with "\n" ensuring the same leading newline.
let TEMPLATE_EMAIL = "\n" + """
Subject: {{RandomString (SliceString "Greetings" "Hello" "Hi")}} from {{FirstName}}!

Dear {{LastName}},

{{RandomString (SliceString "Greetings!" "Hello there!" "Hi, how are you?")}} {{RandomString (SliceString "How's everything going?" "I hope your day is going well." "Sending positive vibes your way.")}}

{{RandomString (SliceString "I trust this email finds you well." "I hope you're doing great." "Hoping this message reaches you in good spirits.")}} {{RandomString (SliceString  "Wishing you a fantastic day!" "May your week be filled with joy." "Sending good vibes your way.")}}

{{Paragraph}}

{{Paragraph}}

{{Paragraph}}

{{RandomString (SliceString "I would appreciate your thoughts on" "I'm eager to hear your feedback on" "I'm curious to know what you think about")}} it. If you have a moment, please feel free to check out the project on {{RandomString (SliceString "GitHub" "GitLab" "Bitbucket")}}

{{RandomString (SliceString "Your insights would be invaluable." "I'm eager to hear what you think." "Feel free to share your opinions with me.")}} {{RandomString (SliceString "Looking forward to your feedback!" "Your perspective is highly valued." "Your thoughts matter to me.")}}

{{RandomString (SliceString "Thank you for your consideration!" "I appreciate your attention to this matter." "Your support means a lot to me.")}} {{RandomString (SliceString "Wishing you a wonderful day!" "Thanks in advance for your time." "Your feedback is greatly appreciated.")}}

{{RandomString (SliceString "Warm regards" "Best wishes" "Kind regards" "Sincerely" "With gratitude")}}
{{FirstName}} {{LastName}}
{{Email}}
{{PhoneFormatted}}
"""

extend Faker {
    /// Returns a random text email document rendered from the upstream
    /// `templateEmail` template.
    ///
    /// @throws IllegalArgumentException when the embedded template fails to execute
    public func emailText(options!: ?EmailOptions = None): String {
        let opts = match (options) {
            case Some(value) => value
            case None => EmailOptions()
        }
        return templateRender(this, TEMPLATE_EMAIL, opts, HashMap<String, TemplateFunc>())
    }
}

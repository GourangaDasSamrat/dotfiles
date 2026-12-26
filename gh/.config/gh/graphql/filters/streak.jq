include "colors" {search: "./"};

[.data.viewer.contributionsCollection.contributionCalendar.weeks[].contributionDays[].contributionCount]
# A run of active days ends at each empty day
| (reduce .[] as $count ({run: 0, longest: 0};
    .run = (if $count > 0 then .run + 1 else 0 end)
    | .longest = ([.longest, .run] | max))) as $totals
# Current streak: count back from today. An empty today does not break it yet.
| reverse
| (if .[0] == 0 then .[1:] else . end)
| {current: (index(0) // length), longest: $totals.longest}
| "\(purple)Current Streak: \(green)\(.current) days\(reset)\n\(purple)Longest Streak: \(cyan)\(.longest) days\(reset)"

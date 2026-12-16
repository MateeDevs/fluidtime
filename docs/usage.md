# Using Fluidtime

1. Open Fluidtime from your menu bar and select **Connect to Solidtime**.
2. In **Account** settings, enter your Solidtime address and an API key from your Solidtime account settings, then select **Connect**.
3. Choose your organization in **Tracking** settings.
4. Add a description, choose a project, and select **Start timer**.

Use **Open Solidtime** whenever you need the full web app. Quitting Fluidtime leaves any running timer active on Solidtime.

## Features

| Make time for your work | Fluidtime takes care of the tracking |
| --- | --- |
| **Start, stop, and switch** | Track a new task or start from one of your five most recent entries. Switching stops the current timer before starting a new one. |
| **See your progress** | Today's, this week's, and this month's main-window totals include your running timer, using your Solidtime account's time zone and week start. |
| **Keep entries accurate** | Expand a History entry to edit its description, project, time, or billability. Edit a running timer directly in the main window or menu bar panel. |
| **Choose your menu bar** | Show the timer duration, today's total, this week's total, a timer status dot, or just the clock icon. Turn off **Show clock icon** in **Settings → Menu bar** to show just the duration. The clock returns when there’s no duration to show. You can also hide seconds or color the active dot using the running project. |
| **Reach it from anywhere** | Toggle the menu with a customizable global keyboard shortcut, and choose whether Fluidtime launches at login. |
| **Connect your account** | Use your Solidtime address and API key, then choose an organization. Your key stays in macOS Keychain. |
| **Keep both views close** | Click the sidebar timer to open **Timer**, or use its separate start/stop button without leaving your current page. The menu bar remains available. Search projects and pin tasks you return to often. Pinned tasks show their project name and color. |
| **Understand your workday** | See day, week, and month totals, charts, daily details, averages, work targets, and a comparison with the previous period. Use the report toolbar to choose a period. To export a CSV, filter **Time entries** and select **Export entries** (⇧⌘E). |
| **Understand lunch time** | Lunch is an estimate from the longest gap between work entries whose midpoint falls between 11:00 and 15:00 in your Solidtime time zone. Change those hours in **Settings → Work schedule**. After work resumes, Calendar shows the estimated gap with a fork and knife icon and its duration. This never creates a timer entry. |
| **Keep earnings private** | Enable earnings in Settings, then use Touch ID to reveal today’s and the selected period’s estimates. Earnings are off by default. Set one fixed hourly rate and currency in Earnings settings; the rate stays in Keychain on your Mac. There is no rate history, and CSV exports never contain private values. |
| **Keep your timer in view** | Start or stop from another app with a shortcut and get a brief on-screen confirmation. Optional idle and long timer reminders ask you to review your entry. |

## Average start and end times

In **Analysis**, each selected day with tracked work contributes its first start and last end in your Solidtime time zone. Empty days never affect these two averages. Overnight entries split at local midnight. Today counts so far, with the current time as the end of a running timer.

## Edit time entries

In **Calendar**, drag up or down on empty space to select a time range in five-minute steps. Review the times, description, project, and billability in the popup. **Save** records the completed entry. **Cancel** or clicking outside discards the draft. To delete an existing entry, open it and confirm deletion using the trash button.

In **Time entries**, search descriptions and filter by project, billability, or period. **Reset filters** returns to this month. Each date shows the time from matching entries that started that day, clipped to the selected period. Click a row to edit it in place. Right-click an entry in **Time entries** or **Calendar** for editing, starting a timer, pinning, duplicating, splitting, or deleting. You can also hover to reveal the start button or open **…** for more actions.

On **Timer**, click the running entry or press **Command–E** to edit it. Type in Description to open the Suggestions dropdown. It skips completed entries that already match both the description and selected project. Choose one by clicking it or using the arrow keys and Return. Confirming fills both the description and its project; typing alone does not change the project. For a running timer, you can also edit its start time, start date, or billability. Use the calendar button for the date. Type a 24-hour time such as **9:30**, **930**, or **1430**. Use the stepper or ↑ and ↓ to adjust one minute at a time. Hold Shift with an arrow key for five minutes. The elapsed time previews changes to the start time while you edit. Select **Save changes** to apply your edits or **Cancel** to discard them.

To open the main window, click the window icon at the top right of the menu bar panel. To refresh manually, use the refresh button at the bottom. Click the account footer in the main window to open **Settings → Account**, or use the adjacent link to open Solidtime.

## Make it yours

Native settings keep your account, tracking preferences, menu bar display, and startup options together.

<p align="center">
  <img src="../.github/screenshots/menu-bar-settings.png" width="540" alt="Fluidtime Menu bar display settings with timer duration, seconds, and project color options">
</p>

The default shortcut to open Fluidtime is **Control–Option–Shift–Command–F** (`⌃⌥⇧⌘F`). **Control–Option–Shift–Command–T** (`⌃⌥⇧⌘T`) starts or stops your timer. Starting uses your most recent completed work entry. Change either shortcut in **Settings → Shortcuts**.

Fluidtime also works with Spotlight, Siri, and the Shortcuts app on macOS. **Start timer** starts a new entry with a description and an optional project, **Continue timer** starts a new entry from a recent one, and **Stop timer** stops the running timer. A running timer stops before a new one starts. Search for a recent entry’s description or project in Spotlight (macOS 15 or later) to start it again. Spotlight results are removed when you disconnect.

**Overview → Work targets** shows how much work you need per remaining weekday to reach this month’s target. Today counts if it’s a weekday. Weekend work contributes, and public holidays are treated like other weekdays. Leave monthly hours blank to use four times your weekly target. If the weekly target is off, Fluidtime uses 20 times your daily target. Enter a fixed monthly target to override this calculation or 0 to turn it off.

Set work targets, lunch hours, and the number of days shown in Calendar in **Settings → Work schedule**. Configure timer alerts in **Settings → Reminders**. A small caption below today’s total estimates when you will reach the daily target, assuming uninterrupted work from now. It appears on the Timer page and in the menu panel; set the daily target to zero to hide it. The main window and menu bar are both available. The Dock icon appears while the main window or Settings is open. Launch at login starts in the menu bar without opening the main window.

Time at work spans the first work entry start to the last work entry end each day, or now while work runs. It includes estimated lunch and other gaps. Earnings use tracked work only, so lunch is not deducted a second time.

Set the fixed preview rate in **Settings → Earnings** after Touch ID verification. Changing it applies to every preview period. Each reveal requires Touch ID; hiding a value, leaving its view, closing its window, locking the Mac, or sleep clears access. Macs without available Touch ID keep private values hidden.

## Screenshots

<table>
  <tr>
    <th>Ready for your next task</th>
    <th>A timer in progress</th>
  </tr>
  <tr>
    <td align="center"><img src="../.github/screenshots/new-timer.png" width="360" alt="Fluidtime menu showing a new timer, project selection, daily and weekly totals, and recent entries"></td>
    <td align="center"><img src="../.github/screenshots/timer-running.png" width="360" alt="Fluidtime menu showing a running Design review timer, edit and stop controls, work totals, and recent entries"></td>
  </tr>
</table>

<details>
  <summary>Explore Time entries, Analysis, and Daily details</summary>

  <p><strong>Time entries</strong></p>
  <img src="../.github/screenshots/time-entries.png" width="1040" alt="Searchable time entry history grouped by day, with project, period, and billability filters and edit, pin, start, and delete actions">

  <p><strong>Analysis</strong></p>
  <img src="../.github/screenshots/analysis.png" width="1040" alt="Work averages, previous-month-to-date comparison, daily duration bars, and project totals">

  <p><strong>Daily details</strong></p>
  <img src="../.github/screenshots/daily-details.png" width="1040" alt="Daily work timelines with work duration, attendance, estimated lunch, other gaps, and first and last entry times">
</details>

[Installation](installation.md) · [Back to Fluidtime](../README.md)

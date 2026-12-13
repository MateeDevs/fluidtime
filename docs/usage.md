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
| **Choose your menu bar** | Show the timer duration, today's total, this week's total, a timer status dot, or just the clock icon. Show or hide seconds, and optionally color the active dot using the running project. |
| **Reach it from anywhere** | Toggle the menu with a customizable global keyboard shortcut, and choose whether Fluidtime launches at login. |
| **Connect your account** | Use your Solidtime address and API key, then choose an organization. Your key stays in macOS Keychain. |
| **Keep both views close** | Click the sidebar timer to open **Timer**, or use its separate start/stop button without leaving your current page. The menu bar remains available. Search projects and pin tasks you return to often. Pinned tasks show their project name and color. |
| **Understand your workday** | See day, week, and month totals, charts, daily details, averages, work targets, and a comparison with the previous period. Use the report toolbar to choose a period. To export a CSV, filter **Time entries** and select **Export entries** (⇧⌘E). |
| **Understand lunch time** | Lunch is an estimate from the longest gap between work entries whose midpoint falls between 11:00 and 15:00 in your Solidtime time zone. Change those hours in Workspace settings. Lunch appears after work resumes and never creates a timer entry. |
| **Keep earnings private** | Enable earnings in Settings, then use Touch ID to reveal today’s and the selected period’s estimates. Earnings are off by default. Set one fixed hourly rate and currency in Earnings settings; the rate stays in Keychain on your Mac. There is no rate history, and CSV exports never contain private values. |
| **Keep your timer in view** | Start or stop from another app with a shortcut and get a brief on-screen confirmation. Optional idle and long timer reminders ask you to review your entry. |

## Edit time entries

In **Time entries**, click a row to expand its editor. On **Timer**, type in Description to see suggestions from completed entries. Choose one by clicking it or using the arrow keys and Return. Confirming fills both the description and its project; typing alone does not change the project. For a running timer, you can also edit its start time, start date, or billability. Use the calendar button for the date and the separate time field to type or step through the time. Select **Save changes** to apply your edits or **Cancel** to discard them.

To refresh manually, open the menu bar panel. Click the account footer in the main window to open **Settings → Account**, or use the adjacent link to open Solidtime.

## iPhone and iPad

The iPhone and iPad app uses the same Solidtime account settings, organization, and pinned tasks per device.

- **iPhone** shows a tab bar with **Timer**, **Time entries**, **Calendar**, **Reports**, and **Settings**. In Reports, tap the title to switch between Overview, Analysis, Daily details, and Invoice.
- **iPad** shows a sidebar in full screen and falls back to the iPhone tab bar in narrow Split View and Slide Over windows. The calendar shows a full week in wide windows and one day at a time in narrow ones; swipe sideways to change days.
- Pull down on any page to refresh. Tap a time entry to edit it in a sheet, swipe right to start it again, swipe left to delete or pin it, or touch and hold for every action, including duplicate and split.
- With a hardware keyboard, use **Command–Return** to start or stop the timer, **Command–R** to refresh, **Command–F** to search time entries, and **Command–0** through **Command–6** to switch pages.
- Face ID or Touch ID reveals private earnings, with no passcode fallback. Fluidtime hides them again when you leave the app.
- Menu bar display, global shortcuts, launch at login, automatic updates, and idle reminders are Mac features and aren't available on iPhone or iPad. Timer confirmations use haptics.

## Make it yours

Native settings keep your account, tracking preferences, menu bar display, and startup options together.

<p align="center">
  <img src="../.github/screenshots/menu-bar-settings.png" width="540" alt="Fluidtime Menu bar display settings with timer duration, seconds, and project color options">
</p>

The default shortcut to open Fluidtime is **Control–Option–Shift–Command–F** (`⌃⌥⇧⌘F`). **Control–Option–Shift–Command–T** (`⌃⌥⇧⌘T`) starts or stops your timer. Starting uses your most recent completed work entry. Change either shortcut in **Settings → Menu bar**.

Configure work targets, lunch hours, and reminders in **Settings → Workspace**. A small caption below today’s total estimates when you will reach the daily target, assuming uninterrupted work from now. It appears on the Timer page and in the menu panel; set the daily target to zero to hide it. The main window and menu bar are both available. The Dock icon appears while the main window or Settings is open. Launch at login starts in the menu bar without opening the main window.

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

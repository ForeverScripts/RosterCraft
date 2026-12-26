# RosterCraft v2.1.0

**RosterCraft** is a *World of Warcraft: Forever* addon that automatically tracks **professions**, **Legacy progression**, **recipes** (known and missing), **gold**, and **bag & bank inventories** across all characters (alts) on your account.

---

## Opening the Interface
* **Minimap Button**: Left-click to open/close the window. Hold left-click to drag the button around the minimap.
* **Slash Commands**: `/rc` or `/rostercraft`

---

## The 3 Main Tabs

### 1. Roster
An overview of all your tracked characters.
* **Profession Filters**: Click a profession icon (or **All**) in the top-left corner to show only characters with that profession.
* **Sorting**: Sort your list by **Recent** (last login), **Name**, or **Level**.
* **Progress Bars**:
  * **Green**: Crafting profession (counts toward Legacy milestones).
  * **Blue**: Gathering profession.
  * **Orange**: Approaching skill cap (fewer than 5 points before the next rank: 75, 150, or 225). Hover over the bar to see the required level or manual.
  * **Gold**: Maxed-out profession (300/300).
* **Recipes**: **Click any profession bar** to open the list of known and missing recipes for that character.
* **Remove a Character**: Hover over a character card and click the `×` icon in the top-right corner.

### 2. Legacy
Automatically tracks your account-wide progress across the **6 crafting professions** (Alchemy, Blacksmithing, Enchanting, Engineering, Leatherworking, Tailoring) and their **3 milestones** (`150`, `225`, `300`), for a total of **18 milestones**.
* Displays the highest skill level reached account-wide for each profession.

### 3. Banks & Bags
Instantly search for any item across **all of your characters' inventories**.
* Type an item name (or item ID) into the search bar.
* **Tip**: Hovering over an item in your bags or bank automatically shows in the tooltip how many copies your other characters own.
* *Note: Remember to open the bank on each character at least once so its contents can be scanned.*

---

## Slash Commands (`/rc`)
* `/rc` or `/rostercraft` — Open / close the main window.
* `/rc gold` — Show / hide gold on character cards and the total.
* `/rc recalc` — Recalculate account-wide Legacy records.
* `/rc lang <en|fr|ru|cn>` — Change the interface language.
* `/rc del <name>` — Remove a character from the database.
* `/rc reset` — Completely reset the database (keeps your language setting).

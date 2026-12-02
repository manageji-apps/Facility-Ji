![Facility Ji logo](Facility-Ji-logo.png)

# Facility Ji

**Facility Management System**

Manages buildings, equipment and routine maintenance of the premises.

Facility Ji runs on **Android phones** and **Windows PCs**, keeps working **without internet**, and shares your organisation's data safely between everyone who uses it.

---

## Who is it for?

Everyone in your organisation gets a role, and sees only what that role needs.

| Role | What they can do |
|---|---|
| **Organisation Admin** | Everything: locations, assets, maintenance, work orders, contracts, users and reports. |
| **Facility Manager** | Plans and assigns work, approves, maintains assets, schedules, meters, contracts and reports. |
| **Technician** | Receives work orders, updates status, closes jobs with notes, does preventive maintenance and meter readings. |
| **Staff / Requester** | Raises facility requests and follows own requests. |
| **Vendor Coordinator** | Service contracts, AMC renewals and vendor work orders. |
| **Viewer / Auditor** | Read-only: assets, work orders, maintenance, contracts and reports. |

---

## What you can manage

Facility Ji has 6 main areas:

- **Locations**
- **Assets & equipment**
- **Preventive maintenance**
- **Work orders**
- **Meter readings**
- **Service contracts**

### Locations

**You record:** Name, Type, Building / floor, Notes.
- **Type:** Building / Floor / Room / Area / Outdoor
- **Shows what belongs to it:** assets here, work orders here, on the same screen.

### Assets & equipment

**You record:** Asset name, Asset tag, Category, Location, Make, Model, Serial number, Installation date, Warranty ends, AMC / service vendor, Status.
- **Category:** Air conditioner / Electrical / Plumbing / Lift / elevator / Generator / UPS / Fire safety / IT / network / Furniture / Vehicle / Other
- **Status:** In service / Under repair / Out of service / Retired
- **Linked to:** location, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **Shows what belongs to it:** work orders, preventive maintenance, service contracts, on the same screen.

### Preventive maintenance

**You record:** Task, Asset, Repeat every (days), Last done, Next due, Assigned technician, Checklist, Status.
- **Status:** Active / Paused
- **Linked to:** asset, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap action:** “Mark done”. Available to: Organisation Admin, Facility Manager, Technician.

### Work orders

**You record:** Problem / job, Type, Priority, Location, Asset, Raised on, Due date, Assigned to, Status, Completed on, Cost, Details, Completion note.
- **Type:** Repair / Preventive / Inspection / Installation / Cleaning / Other
- **Priority:** Low / Medium / High / Urgent
- **Status:** New / Assigned / In progress / On hold / Completed / Cancelled
- **Linked to:** location, asset, so you pick them from a list instead of retyping.
- **Numbered automatically:** WO-yyyy-nnn.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.
- **One-tap actions:** “Start work”, “Put on hold”, “Complete”. Available to: Organisation Admin, Facility Manager, Technician.
- **One-tap action:** “Cancel”.

### Meter readings

**You record:** Date, Meter type, Meter / location, Reading, Consumption, Notes.
- **Meter type:** Electricity / Water / Generator (diesel) / Gas / Other

### Service contracts

**You record:** Vendor, Scope of service, Asset (if for one asset), Starts, Ends, Amount, Contact, Status, Renewal notes.
- **Status:** Active / Expired / Terminated
- **Linked to:** asset, so you pick them from a list instead of retyping.
- **Colour-coded rows:** light red when overdue or expired, orange when due soon, green when fine.

### Highlights

Beyond simple record keeping, Facility Ji includes:

- Locations.
- Assets (warranty alerts).
- Work orders (request > assign > start > complete) with priorities and due dates.
- Preventive maintenance (Mark done moves the next due date).
- Meter readings with automatic consumption.
- Service contracts with renewal alerts.
- 8 reports.

---

## Alerts that tell you what needs attention

Rows are colour-coded, and an alerts screen lists everything that needs attention. It is worked out on your own device, so it works offline too.

- 🔴 **Light red**: Overdue maintenance / contract expired. Due date has passed.
- 🟠 **Orange**: Due soon. Maintenance or warranty due within the alert period.
- 🟢 **Green**: Up to date. No action pending.

---

## Dashboard, search and reports

- **Dashboard:** the figures that matter at a glance, items that need attention, and shortcuts to every area.
- **Search:** one search box across everything you are allowed to see.
- **7 ready-made reports:**

  - Work orders
  - Open and overdue work orders
  - Preventive maintenance due
  - Asset register
  - Warranty and contract expiry
  - Maintenance cost by asset
  - Utility consumption

  Choose a report and a period, view it on screen, or download it as **Excel, PDF or CSV**.

---

## Who can see and change what

*Edit* means the role can add and change records; *View* means read-only.

| Module | Organisation Admin | Facility Manager | Technician | Staff / Requester | Vendor Coordinator | Viewer / Auditor |
|---|---|---|---|---|---|---|
| Locations | Edit | Edit | View | View | View | View |
| Assets & equipment | Edit | Edit | Edit | View | View | View |
| Preventive maintenance | Edit | Edit | Edit | – | – | View |
| Work orders | Edit | Edit | Edit | Edit | View | View |
| Meter readings | Edit | Edit | Edit | – | – | View |
| Service contracts | Edit | Edit | – | – | Edit | View |

People can be assigned to specific branches, and then see only the records of the branches they belong to. This is checked on the device **and again** in the organisation's shared sheet, so hiding a screen is never the only protection.

---

## Works without internet

Every phone and PC keeps its own copy of your data. You can add and change records anywhere, with or without a connection. When the internet is available, the app shares changes with your organisation's **own Google Sheet**, which holds the shared copy. There is no other server and no subscription server to depend on.

If two people change the same record at the same time, the app shows both versions **side by side** and lets you choose which to keep. Nothing is overwritten silently.

---

## Signing in (no passwords to remember)

1. **The administrator sets up the organisation once.** Choose *I am the admin*, enter your mobile number, name and organisation name, and connect the organisation's own Google Sheet by pasting a small script (an in-app guide walks you through it, with a *Copy script* button). The organisation is created and an **invite code** is shown.
2. **Each team member asks for access.** Choose *I am a user*, enter your mobile number, name and the invite code, and tap *Request access*.
3. **The administrator approves** the request under *Users & roles* and gives the person one or more roles.
4. From then on the app **opens straight in**. Each approved device keeps its own secret key; the shared sheet stores only a fingerprint of it.

The administrator can approve or reject requests, change roles, disable a person who has left, sign everyone out of every device, and recover the organisation on a new phone or PC with the admin key.

---

## Backup, history and your data

- **Password-protected backups:** create an encrypted backup of everything on your device, store it wherever you like, and check that it can be restored.
- **Change history:** an audit log records who changed what, and when.
- **Your own logo and organisation name:** the administrator can set them in the app.
- **Your data is yours:** it lives on your devices and in your own Google Sheet.

---

## Where things stand today

The **Android app** and the **Windows app** are both built (26 Nov 2026) and have passed our automated checks of the screens, forms, reports and business rules, and of the permission rules in the shared sheet.

**What this means for you**

- The Android app is a ready-to-install file and the Windows app is a ready-to-run folder. Neither is in the Google Play Store or the Microsoft Store yet.
- We have not yet tried them on real devices in the field. If you would like to pilot it with your team, contact us.

**Not included yet**

- Floor plans / QR asset tags
- Photo attachments
- Vendor portal

---

## Frequently asked questions

**Do we need internet to use Facility Ji?**  
No. Everything works offline. Internet is only needed to share changes between devices.

**Where is our data stored?**  
On each device, and in a Google Sheet that belongs to your organisation. We do not keep your data on our servers.

**Can several people use it at once?**  
Yes. Each person is approved by the administrator and given a role. Changes are shared when devices connect.

**What if someone leaves the organisation?**  
The administrator disables the account, and can sign that person out of every device.

**We have more than one branch. Can each see its own records?**  
Yes. Assign people to a branch and they see only that branch's records.

**Can I take my data out?**  
Yes. Every report can be downloaded as Excel, PDF or CSV, and encrypted backups can be created at any time.

**Is there an iPhone version?**  
Not yet. Today there are Android and Windows apps.

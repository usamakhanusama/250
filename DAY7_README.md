# Usama (2023331088): Day 7, CR Panel

Ei zip e tomar **Day 7** er kaj ache. Tomar **Day 6** er kaj (password reset) jodi ekhono main e na giye thake, setao ache. Script nije bujhe nibe kon ta lagbe.

## Ki ki banano hoyeche

### 1. Lab Room Booking (`backend/internal/labbooking`)
- **Lab:** Lab 630, Lab 303, Lab 304. Shokal 08:00 theke 18:00 porjonto, adha ghonta (30 minute) er slot e.
- **Ke book korte pare (RBAC):**
  - CR (`CR_REG_NOS` e jar reg no ache): shudhu **nijer batch** er jonno.
  - Teacher: je kono batch er jonno.
  - Shadharon student: shudhu schedule **dekhte** pare.
- **Conflict:** ek lab e jodi 10:00–12:00 booked thake, tahole 11:00–13:00 book korle server **409 Conflict** dey. Shathe bole dey ke book koreche ("Lab 630 is already booked 10:00-12:00 by ... (CSE 23)").
  - Back-to-back booking (12:00–13:00) cholbe.
  - Ek batch eki shomoy duita lab e thakte parbe na.
- **Race condition:** duijon CR eki muhurte "Book" chaple dujonei jeno slot na pay, tai check ar insert eki lock er bhitore hoy.
  - Local e Go `sync.Mutex` diye.
  - Postgres e `pg_advisory_xact_lock` diye.
  - Test e 20 ta goroutine eksathe book kore, thik 1 jon pay.
- **Free slot:** proti lab er kon shomoy ta khali, server hishab kore dey (`freeSlots`).
- **Validation:** atit er date cholbe na, 30 din er beshi agae cholbe na, 3 ghontar beshi booking cholbe na, ajker age-i periye jaowa shomoy cholbe na.
- **Rate limit:** ek IP theke ek minute e 10 ta booking, eksathe 3 tar beshi na.

### 2. Class Discussion (`backend/internal/discussion`)
- **Channel:**
  - `batch-2023` er moto proti batch er jonno ekta channel: oi batch er student, CR ar teacher.
  - `cr-council`: shob batch er CR ar teacher. Lab clash ar class planning niye alap er jonno.
- **Access check:** URL e onno batch er channel likhle **403** pay. Ei check Go te `canAccess` e hoy.
- **Message:** 1 theke 1000 character, invisible control character shoriye fela hoy. Ek minute e 20 ta.
- **Delete:** nijer message nije delete korte pare. Teacher je karo message delete korte pare (moderation).

### 3. Frontend
- `CRPanel.tsx`: student dashboard e **"CR Panel · Labs & Chat"** tab.
- `LabBooking.tsx`: 3 ta lab er timeline, booking form, ar booking cancel.
- `Discussion.tsx`: channel list ar chat. Proti 8 second por por notun message ane.
- Teacher Panel e **Lab Bookings** ar **CR & Class Chat** tab.

### 4. Database
- `migrations/000005_day7_labs_discussion.up.sql`: `lab_bookings` ar `discussion_messages` table.
- `db.EnsureSchema` server start howar shomoy eta nije chalay.

## Kivabe push korbe

**Mac / Linux:**
```bash
unzip usama_part_day7.zip
cd usama_part_day7
./PUSH_DAY7_TO_GITHUB.sh /path/to/proj250
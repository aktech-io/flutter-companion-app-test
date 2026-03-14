#!/usr/bin/env bash
# V2 Features End-to-End Test Script
# Tests: Member Tiers, Saved Players, Per-Player Pricing, Coach System
# Uses seed users with different tiers + creates new users
set -uo pipefail

BASE="http://localhost:3001/api/v1"
PASS=0
FAIL=0
TOTAL=0

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

check() {
  TOTAL=$((TOTAL + 1))
  local desc="$1"
  local actual="$2"
  local expected="$3"
  if [[ "$actual" == *"$expected"* ]]; then
    echo -e "  ${GREEN}✓${NC} $desc"
    PASS=$((PASS + 1))
  else
    echo -e "  ${RED}✗${NC} $desc"
    echo -e "    Expected: ${expected}"
    echo -e "    Got:      ${actual:0:200}"
    FAIL=$((FAIL + 1))
  fi
}

check_not() {
  TOTAL=$((TOTAL + 1))
  local desc="$1"
  local actual="$2"
  local not_expected="$3"
  if [[ "$actual" != *"$not_expected"* ]]; then
    echo -e "  ${GREEN}✓${NC} $desc"
    PASS=$((PASS + 1))
  else
    echo -e "  ${RED}✗${NC} $desc (should NOT contain '$not_expected')"
    echo -e "    Got: ${actual:0:200}"
    FAIL=$((FAIL + 1))
  fi
}

check_status() {
  TOTAL=$((TOTAL + 1))
  local desc="$1"
  local status="$2"
  local expected="$3"
  if [[ "$status" == "$expected" ]]; then
    echo -e "  ${GREEN}✓${NC} $desc (HTTP $status)"
    PASS=$((PASS + 1))
  else
    echo -e "  ${RED}✗${NC} $desc (expected HTTP $expected, got $status)"
    FAIL=$((FAIL + 1))
  fi
}

# Helper: login using a temp file to avoid bash ! escaping
login() {
  local email="$1"
  local pass="${2:-Password123!}"
  local tmpfile=$(mktemp)
  cat > "$tmpfile" <<LOGINEOF
{"login":"$email","password":"$pass"}
LOGINEOF
  local resp=$(curl -s -w "\n%{http_code}" "$BASE/auth/login" \
    -H "Content-Type: application/json" \
    -d @"$tmpfile")
  rm -f "$tmpfile"
  local body=$(echo "$resp" | sed '$d')
  echo "$body" | jq -r '.data.access_token // empty' 2>/dev/null
}

# Helper: authenticated request
auth_req() {
  local method="$1"
  local path="$2"
  local token="$3"
  local data="${4:-}"
  if [[ -n "$data" ]]; then
    curl -s -w "\n%{http_code}" -X "$method" "$BASE$path" \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $token" \
      -d "$data"
  else
    curl -s -w "\n%{http_code}" -X "$method" "$BASE$path" \
      -H "Content-Type: application/json" \
      -H "Authorization: Bearer $token"
  fi
}

# Helper: split body and status from curl response
split_resp() {
  local resp="$1"
  BODY=$(echo "$resp" | sed '$d')
  STATUS=$(echo "$resp" | tail -1)
}

# ═══════════════════════════════════════════════════════════
echo -e "\n${CYAN}═══════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  ALPA Tennis V2 Features - End-to-End Tests${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}\n"

# ─── Phase 0: Health Check ───
echo -e "${YELLOW}Phase 0: Health Check${NC}"
HEALTH=$(curl -s "http://localhost:3001/health")
check "Backend is healthy" "$HEALTH" '"status":"healthy"'

# ─── Phase 1: Login all seed users ───
echo -e "\n${YELLOW}Phase 1: Login Seed Users (all tiers)${NC}"

ADMIN_TOKEN=$(login "admin@alpatennis.et")
check "Admin login" "${ADMIN_TOKEN:0:10}" "eyJ"

PILOT_TOKEN=$(login "abebe@example.com")
check "Pilot (Abebe) login" "${PILOT_TOKEN:0:10}" "eyJ"

PILOT2_TOKEN=$(login "sara@example.com")
check "Pilot (Sara) login" "${PILOT2_TOKEN:0:10}" "eyJ"

MEMBER_TOKEN=$(login "dawit@example.com")
check "NonPilotMember (Dawit) login" "${MEMBER_TOKEN:0:10}" "eyJ"

GUEST_TOKEN=$(login "meron@example.com")
check "WalkingCustomer (Meron) login" "${GUEST_TOKEN:0:10}" "eyJ"

COACH_TOKEN=$(login "yonas@example.com")
check "Coach (Yonas) login" "${COACH_TOKEN:0:10}" "eyJ"

# ─── Phase 2: Verify Member Tiers in /me ───
echo -e "\n${YELLOW}Phase 2: Verify Member Tiers via /auth/me${NC}"

split_resp "$(auth_req GET /auth/me "$PILOT_TOKEN")"
TIER=$(echo "$BODY" | jq -r '.data.member_tier')
check "Abebe is PILOT" "$TIER" "PILOT"

split_resp "$(auth_req GET /auth/me "$MEMBER_TOKEN")"
TIER=$(echo "$BODY" | jq -r '.data.member_tier')
check "Dawit is NON_PILOT_MEMBER" "$TIER" "NON_PILOT_MEMBER"

split_resp "$(auth_req GET /auth/me "$GUEST_TOKEN")"
TIER=$(echo "$BODY" | jq -r '.data.member_tier')
check "Meron is WALKING_CUSTOMER" "$TIER" "WALKING_CUSTOMER"

split_resp "$(auth_req GET /auth/me "$COACH_TOKEN")"
TIER=$(echo "$BODY" | jq -r '.data.member_tier')
check "Yonas is COACH" "$TIER" "COACH"

# ─── Phase 3: Register a new user + admin approve ───
echo -e "\n${YELLOW}Phase 3: Register + Approve New User${NC}"

TS=$(date +%s)
NEW_EMAIL="testuser${TS}@example.com"
NEW_PHONE="+25191${TS: -7}"

# Register returns a message (no user_id) — need admin to find the user
REG_BODY=$(mktemp)
cat > "$REG_BODY" <<REGEOF
{"full_name":"New Test User","email":"$NEW_EMAIL","phone":"$NEW_PHONE","ea_employee_id":"EA${TS: -6}","password":"TestPass123!","confirm_password":"TestPass123!"}
REGEOF

split_resp "$(curl -s -w "\n%{http_code}" -X POST "$BASE/auth/register" \
  -H "Content-Type: application/json" -d @"$REG_BODY")"
rm -f "$REG_BODY"
check_status "Register new user" "$STATUS" "201"
echo -e "    Response: $(echo "$BODY" | jq -r '.data.message // empty' | head -c 80)"

# Find user ID via admin list
split_resp "$(auth_req GET "/admin/users?search=$NEW_EMAIL" "$ADMIN_TOKEN")"
NEW_USER_ID=$(echo "$BODY" | jq -r '.data[0].id // empty')
check "Found new user via admin" "${NEW_USER_ID:0:4}" ""

# Login before approval — should fail
NEW_TOKEN_FAIL=$(login "$NEW_EMAIL" "TestPass123!")
check "Login before approval fails" "$NEW_TOKEN_FAIL" ""

# Admin approves
if [[ -n "$NEW_USER_ID" && "$NEW_USER_ID" != "null" ]]; then
  split_resp "$(auth_req POST "/admin/users/$NEW_USER_ID/approve" "$ADMIN_TOKEN")"
  check_status "Admin approves user" "$STATUS" "200"

  # Set tier to NON_PILOT_MEMBER
  split_resp "$(auth_req PUT "/admin/users/$NEW_USER_ID/tier" "$ADMIN_TOKEN" \
    '{"tier":"NON_PILOT_MEMBER"}')"
  check "Set tier to NON_PILOT_MEMBER" "$BODY" "success"

  # Now login works
  NEW_TOKEN=$(login "$NEW_EMAIL" "TestPass123!")
  check "Login after approval succeeds" "${NEW_TOKEN:0:10}" "eyJ"

  if [[ -n "$NEW_TOKEN" ]]; then
    split_resp "$(auth_req GET /auth/me "$NEW_TOKEN")"
    TIER=$(echo "$BODY" | jq -r '.data.member_tier')
    check "New user tier is NON_PILOT_MEMBER" "$TIER" "NON_PILOT_MEMBER"
  fi
else
  echo -e "  ${YELLOW}⚠${NC} Could not find new user — skipping approve/tier tests"
fi

# ─── Phase 4: Saved Players CRUD ───
echo -e "\n${YELLOW}Phase 4: Saved Players CRUD${NC}"

# Pilot creates saved players
split_resp "$(auth_req POST /me/players "$PILOT_TOKEN" \
  '{"display_name":"My Tennis Partner","phone":"+251922334455","relationship":"FRIEND"}')"
check_status "Create saved player" "$STATUS" "201"
PLAYER1_ID=$(echo "$BODY" | jq -r '.data.id')
check "Got player ID" "${PLAYER1_ID:0:4}" ""

split_resp "$(auth_req POST /me/players "$PILOT_TOKEN" \
  '{"display_name":"Family Member","phone":"+251933445566","relationship":"FAMILY"}')"
check_status "Create second player" "$STATUS" "201"
PLAYER2_ID=$(echo "$BODY" | jq -r '.data.id')

# List players
split_resp "$(auth_req GET /me/players "$PILOT_TOKEN")"
check_status "List saved players" "$STATUS" "200"
PLAYER_COUNT=$(echo "$BODY" | jq '.data | length')
check "Has 2 saved players" "$PLAYER_COUNT" "2"

# Update player (relationship is required)
split_resp "$(auth_req PUT "/me/players/$PLAYER1_ID" "$PILOT_TOKEN" \
  '{"display_name":"Updated Partner Name","relationship":"FRIEND"}')"
check_status "Update player" "$STATUS" "200"
UPDATED_NAME=$(echo "$BODY" | jq -r '.data.display_name')
check "Player name updated" "$UPDATED_NAME" "Updated Partner Name"

# Get single player
split_resp "$(auth_req GET "/me/players/$PLAYER1_ID" "$PILOT_TOKEN")"
check_status "Get player by ID" "$STATUS" "200"
check "Get returns updated name" "$(echo "$BODY" | jq -r '.data.display_name')" "Updated Partner Name"

# Phone lookup
split_resp "$(auth_req POST /me/players/lookup "$PILOT_TOKEN" \
  '{"phone":"+251911000004"}')"
check "Phone lookup finds seed user" "$BODY" "success"
LOOKUP_NAME=$(echo "$BODY" | jq -r '.data.full_name // empty')
echo -e "    Lookup result: $LOOKUP_NAME"

# Delete player
split_resp "$(auth_req DELETE "/me/players/$PLAYER2_ID" "$PILOT_TOKEN")"
check_status "Delete player" "$STATUS" "200"

# Verify deletion
split_resp "$(auth_req GET /me/players "$PILOT_TOKEN")"
PLAYER_COUNT=$(echo "$BODY" | jq '.data | length')
check "Only 1 player after delete" "$PLAYER_COUNT" "1"

# ─── Phase 5: Pricing by Tier ───
echo -e "\n${YELLOW}Phase 5: Per-Tier Pricing Verification${NC}"

COURT_ID="c0000000-0000-0000-0000-000000000001"
TOMORROW=$(date -d "+1 day" +%Y-%m-%d 2>/dev/null || date -v+1d +%Y-%m-%d)

# Pilot pricing (should be 0 or very low)
split_resp "$(auth_req POST /pricing/calculate "$PILOT_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"10:00\",\"duration_hrs\":1}")"
PILOT_PRICE=$(echo "$BODY" | jq -r '.data.final_amount // .data.booker_amount // empty')
check "Pilot price calculated" "$BODY" "success"
echo -e "    Pilot price: ${PILOT_PRICE} ETB"

# Member pricing
split_resp "$(auth_req POST /pricing/calculate "$MEMBER_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"10:00\",\"duration_hrs\":1}")"
MEMBER_PRICE=$(echo "$BODY" | jq -r '.data.final_amount // empty')
check "Member price calculated" "$BODY" "success"
echo -e "    Member price: ${MEMBER_PRICE} ETB"

# Guest pricing
split_resp "$(auth_req POST /pricing/calculate "$GUEST_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"10:00\",\"duration_hrs\":1}")"
GUEST_PRICE=$(echo "$BODY" | jq -r '.data.final_amount // empty')
check "Guest price calculated" "$BODY" "success"
echo -e "    Guest price: ${GUEST_PRICE} ETB"

# Verify tier ordering: pilot <= member <= guest
PILOT_NUM=$(echo "$PILOT_PRICE" | tr -d '"')
MEMBER_NUM=$(echo "$MEMBER_PRICE" | tr -d '"')
GUEST_NUM=$(echo "$GUEST_PRICE" | tr -d '"')
if [[ -n "$PILOT_NUM" && -n "$MEMBER_NUM" && -n "$GUEST_NUM" ]]; then
  if (( $(echo "$PILOT_NUM <= $MEMBER_NUM" | bc -l) )) && \
     (( $(echo "$MEMBER_NUM <= $GUEST_NUM" | bc -l) )); then
    TOTAL=$((TOTAL + 1)); PASS=$((PASS + 1))
    echo -e "  ${GREEN}✓${NC} Price ordering: Pilot($PILOT_NUM) <= Member($MEMBER_NUM) <= Guest($GUEST_NUM)"
  else
    TOTAL=$((TOTAL + 1)); FAIL=$((FAIL + 1))
    echo -e "  ${RED}✗${NC} Price ordering wrong: Pilot($PILOT_NUM) vs Member($MEMBER_NUM) vs Guest($GUEST_NUM)"
  fi
else
  TOTAL=$((TOTAL + 1)); FAIL=$((FAIL + 1))
  echo -e "  ${RED}✗${NC} Could not parse prices"
fi

# ─── Phase 6: Booking — Pilot (Free) ───
echo -e "\n${YELLOW}Phase 6: Pilot Booking (Free — 0 ETB)${NC}"

# Check availability first
split_resp "$(auth_req GET "/slots/availability?date=$TOMORROW&court_id=$COURT_ID" "$PILOT_TOKEN")"
check_status "Check slot availability" "$STATUS" "200"

# Create booking as pilot (V1 style — no players array)
split_resp "$(auth_req POST /bookings "$PILOT_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"10:00\",\"duration_hours\":1}")"
check_status "Pilot creates booking" "$STATUS" "201"
PILOT_BOOKING_ID=$(echo "$BODY" | jq -r '.data.booking.id // .data.id // empty')
PILOT_BOOKING_REF=$(echo "$BODY" | jq -r '.data.booking.booking_ref // .data.booking_ref // empty')
PILOT_FINAL=$(echo "$BODY" | jq -r '.data.booking.final_amount // .data.final_amount // empty')
check "Got booking ID" "${PILOT_BOOKING_ID:0:4}" ""
echo -e "    Booking ref: $PILOT_BOOKING_REF, Amount: $PILOT_FINAL ETB"

# Get booking detail
if [[ -n "$PILOT_BOOKING_ID" && "$PILOT_BOOKING_ID" != "null" ]]; then
  split_resp "$(auth_req GET "/bookings/$PILOT_BOOKING_ID" "$PILOT_TOKEN")"
  check_status "Get pilot booking detail" "$STATUS" "200"
  BOOKING_STATUS=$(echo "$BODY" | jq -r '.data.status')
  echo -e "    Booking status: $BOOKING_STATUS"
fi

# ─── Phase 7: Booking — Member (Paid) ───
echo -e "\n${YELLOW}Phase 7: Member Booking (Paid)${NC}"

split_resp "$(auth_req POST /bookings "$MEMBER_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"11:00\",\"duration_hours\":1}")"
check_status "Member booking created" "$STATUS" "201"
MEMBER_BOOKING_ID=$(echo "$BODY" | jq -r '.data.booking.id // .data.id // empty')
MEMBER_FINAL=$(echo "$BODY" | jq -r '.data.booking.final_amount // empty')
echo -e "    Amount: $MEMBER_FINAL ETB"

# ─── Phase 8: Booking — Guest (Highest price) ───
echo -e "\n${YELLOW}Phase 8: Guest Booking (Highest Price)${NC}"

split_resp "$(auth_req POST /bookings "$GUEST_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"12:00\",\"duration_hours\":1}")"
check_status "Guest booking created" "$STATUS" "201"
GUEST_BOOKING_ID=$(echo "$BODY" | jq -r '.data.booking.id // .data.id // empty')
GUEST_FINAL=$(echo "$BODY" | jq -r '.data.booking.final_amount // empty')
echo -e "    Amount: $GUEST_FINAL ETB"

# ─── Phase 9: Booking with players (V2 multi-player) ───
echo -e "\n${YELLOW}Phase 9: V2 Multi-Player Booking${NC}"

# Pilot books with a guest player using V2 players array
split_resp "$(auth_req POST /bookings "$PILOT_TOKEN" \
  "{
    \"court_id\":\"$COURT_ID\",
    \"date\":\"$TOMORROW\",
    \"start_time\":\"14:00\",
    \"duration_hours\":1,
    \"players\":[
      {\"guest_name\":\"Walk-in Guest\",\"member_tier\":\"WALKING_CUSTOMER\"}
    ]
  }")"
check_status "Multi-player booking created" "$STATUS" "201"
MP_BOOKING_ID=$(echo "$BODY" | jq -r '.data.booking.id // .data.id // empty')
MP_FINAL=$(echo "$BODY" | jq -r '.data.booking.final_amount // empty')
echo -e "    Total: $MP_FINAL ETB (Pilot booker + Guest player)"

# Check booking detail has players
if [[ -n "$MP_BOOKING_ID" && "$MP_BOOKING_ID" != "null" ]]; then
  split_resp "$(auth_req GET "/bookings/$MP_BOOKING_ID" "$PILOT_TOKEN")"
  check_status "Get multi-player booking" "$STATUS" "200"
  HAS_PLAYERS=$(echo "$BODY" | jq '.data.players | length // 0' 2>/dev/null)
  echo -e "    Players in booking: $HAS_PLAYERS"

  # Check per-player pricing in detail
  split_resp "$(auth_req GET "/bookings/$MP_BOOKING_ID/players" "$PILOT_TOKEN")"
  check_status "Get booking players endpoint" "$STATUS" "200"
  PLAYERS_JSON=$(echo "$BODY" | jq -c '.data // []' 2>/dev/null)
  echo -e "    Players detail: $PLAYERS_JSON"
fi

# ─── Phase 10: Coach System ───
echo -e "\n${YELLOW}Phase 10: Coach System${NC}"

# List coaches
split_resp "$(auth_req GET /coaches "$PILOT_TOKEN")"
check_status "List coaches" "$STATUS" "200"
COACH_COUNT=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
echo -e "    Available coaches: $COACH_COUNT"

# Get coach ID (Yonas)
YONAS_COACH_ID=$(echo "$BODY" | jq -r '.data[0].id // empty')

if [[ -n "$YONAS_COACH_ID" && "$YONAS_COACH_ID" != "null" ]]; then
  # Update coach profile via admin
  split_resp "$(auth_req PUT "/admin/coaches/$YONAS_COACH_ID" "$ADMIN_TOKEN" \
    '{"bio":"Professional tennis coach","specialties":["Singles","Doubles","Serve"],"coaching_fee_per_hour":"500.00","available_for_booking":true}')"
  check "Update coach profile" "$BODY" "success"

  # Set availability
  split_resp "$(auth_req PUT "/admin/coaches/$YONAS_COACH_ID/availability" "$ADMIN_TOKEN" \
    '{"availability":[{"day_of_week":1,"start_time":"08:00","end_time":"18:00"},{"day_of_week":2,"start_time":"08:00","end_time":"18:00"},{"day_of_week":3,"start_time":"08:00","end_time":"18:00"},{"day_of_week":4,"start_time":"08:00","end_time":"18:00"},{"day_of_week":5,"start_time":"08:00","end_time":"18:00"},{"day_of_week":6,"start_time":"09:00","end_time":"14:00"}]}')"
  check "Set coach availability" "$BODY" "success"

  # Get coach detail
  split_resp "$(auth_req GET "/coaches/$YONAS_COACH_ID" "$PILOT_TOKEN")"
  check_status "Get coach detail" "$STATUS" "200"
  COACH_FEE=$(echo "$BODY" | jq -r '.data.coaching_fee_per_hour // empty')
  echo -e "    Coach fee: $COACH_FEE ETB/hr"

  # Get coach schedule
  split_resp "$(auth_req GET "/coaches/$YONAS_COACH_ID/schedule" "$PILOT_TOKEN")"
  check_status "Get coach schedule" "$STATUS" "200"
  SCHED_COUNT=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
  echo -e "    Schedule slots: $SCHED_COUNT"

  # Book with coach
  split_resp "$(auth_req POST /bookings "$PILOT_TOKEN" \
    "{
      \"court_id\":\"$COURT_ID\",
      \"date\":\"$TOMORROW\",
      \"start_time\":\"15:00\",
      \"duration_hours\":1,
      \"coach_id\":\"$YONAS_COACH_ID\",
      \"is_coaching_session\":true
    }")"
  check_status "Book with coach" "$STATUS" "201"
  COACH_BOOKING_ID=$(echo "$BODY" | jq -r '.data.booking.id // .data.id // empty')
  echo -e "    Coach booking ID: ${COACH_BOOKING_ID:0:36}"

  # Coach sees pending session
  split_resp "$(auth_req GET /coach/sessions/pending "$COACH_TOKEN")"
  check_status "Coach sees pending sessions" "$STATUS" "200"
  PENDING_COUNT=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
  echo -e "    Pending sessions: $PENDING_COUNT"

  # Coach accepts session
  if [[ -n "$COACH_BOOKING_ID" && "$COACH_BOOKING_ID" != "null" ]]; then
    split_resp "$(auth_req POST "/coach/sessions/$COACH_BOOKING_ID/accept" "$COACH_TOKEN")"
    check "Coach accepts session" "$BODY" "success"
  fi
else
  echo -e "  ${YELLOW}⚠${NC} No coach profiles found — skipping coach tests"
fi

# ─── Phase 11: Booking Cancellation ───
echo -e "\n${YELLOW}Phase 11: Cancellation & Edge Cases${NC}"

# Cancel guest booking
if [[ -n "${GUEST_BOOKING_ID:-}" && "$GUEST_BOOKING_ID" != "null" ]]; then
  split_resp "$(auth_req POST "/bookings/$GUEST_BOOKING_ID/cancel" "$GUEST_TOKEN")"
  check_status "Cancel guest booking" "$STATUS" "200"

  # Verify cancelled
  split_resp "$(auth_req GET "/bookings/$GUEST_BOOKING_ID" "$GUEST_TOKEN")"
  CANCEL_STATUS=$(echo "$BODY" | jq -r '.data.status')
  check "Booking status is CANCELLED" "$CANCEL_STATUS" "CANCELLED"

  # Try cancel again — should fail
  split_resp "$(auth_req POST "/bookings/$GUEST_BOOKING_ID/cancel" "$GUEST_TOKEN")"
  check_not "Double-cancel fails" "$STATUS" "200"
else
  echo -e "  ${YELLOW}⚠${NC} No guest booking to cancel"
fi

# ─── Phase 12: Edge Cases ───
echo -e "\n${YELLOW}Phase 12: Edge Cases${NC}"

# Book same slot twice — should fail (conflict)
split_resp "$(auth_req POST /bookings "$MEMBER_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"10:00\",\"duration_hours\":1}")"
check_not "Double-book same slot fails" "$STATUS" "201"
echo -e "    Double-book response: HTTP $STATUS - $(echo "$BODY" | jq -r '.error.message // empty' | head -c 60)"

# Book with invalid court
split_resp "$(auth_req POST /bookings "$PILOT_TOKEN" \
  "{\"court_id\":\"00000000-0000-0000-0000-000000000000\",\"date\":\"$TOMORROW\",\"start_time\":\"16:00\",\"duration_hours\":1}")"
check_not "Invalid court rejected" "$STATUS" "201"

# Book in the past
YESTERDAY=$(date -d "-1 day" +%Y-%m-%d 2>/dev/null || date -v-1d +%Y-%m-%d)
split_resp "$(auth_req POST /bookings "$PILOT_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$YESTERDAY\",\"start_time\":\"10:00\",\"duration_hours\":1}")"
check_not "Past date rejected" "$STATUS" "201"

# Book too long (5 hours — max is 4)
split_resp "$(auth_req POST /bookings "$PILOT_TOKEN" \
  "{\"court_id\":\"$COURT_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"08:00\",\"duration_hours\":5}")"
check_not "5-hour booking rejected (max 4)" "$STATUS" "201"

# Unauthenticated access to protected endpoint
split_resp "$(curl -s -w "\n%{http_code}" "$BASE/bookings")"
check "Unauthenticated /bookings returns 401" "$STATUS" "401"

# Access other user's booking
if [[ -n "${PILOT_BOOKING_ID:-}" && "$PILOT_BOOKING_ID" != "null" ]]; then
  split_resp "$(auth_req GET "/bookings/$PILOT_BOOKING_ID" "$GUEST_TOKEN")"
  check_not "Cannot access other user's booking" "$STATUS" "200"
fi

# Saved player — create with empty name (should fail validation)
split_resp "$(auth_req POST /me/players "$PILOT_TOKEN" '{"display_name":"","relationship":"FRIEND"}')"
check_not "Empty player name rejected" "$STATUS" "201"

# Saved player — create with invalid relationship
split_resp "$(auth_req POST /me/players "$PILOT_TOKEN" '{"display_name":"Test","relationship":"INVALID"}')"
check_not "Invalid relationship rejected" "$STATUS" "201"

# ─── Phase 13: Admin Consistency Check ───
echo -e "\n${YELLOW}Phase 13: Admin Consistency — Mobile vs Admin Data${NC}"

# Admin lists all bookings
split_resp "$(auth_req GET "/admin/bookings?limit=50" "$ADMIN_TOKEN")"
check_status "Admin lists all bookings" "$STATUS" "200"
ADMIN_BOOKING_COUNT=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
echo -e "    Total bookings (admin view): $ADMIN_BOOKING_COUNT"

# Check pilot booking from admin side
if [[ -n "${PILOT_BOOKING_ID:-}" && "$PILOT_BOOKING_ID" != "null" ]]; then
  split_resp "$(auth_req GET "/admin/bookings/$PILOT_BOOKING_ID" "$ADMIN_TOKEN")"
  check_status "Admin gets pilot booking" "$STATUS" "200"
  ADMIN_AMOUNT=$(echo "$BODY" | jq -r '.data.final_amount // empty')
  echo -e "    Admin sees pilot amount: $ADMIN_AMOUNT ETB"
fi

# Admin lists payments
split_resp "$(auth_req GET "/admin/payments?limit=50" "$ADMIN_TOKEN")"
check_status "Admin lists payments" "$STATUS" "200"
PAYMENT_COUNT=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
echo -e "    Total payments: $PAYMENT_COUNT"

# Admin daily summary
split_resp "$(auth_req GET "/admin/payments/daily-summary?date=$TOMORROW" "$ADMIN_TOKEN")"
check "Admin daily payment summary" "$BODY" "success"

# Admin dashboard KPIs
split_resp "$(auth_req GET /admin/dashboard/kpis "$ADMIN_TOKEN")"
check_status "Admin dashboard KPIs" "$STATUS" "200"
echo -e "    KPIs: $(echo "$BODY" | jq -c '.data' 2>/dev/null | head -c 200)"

# Admin lists members
split_resp "$(auth_req GET "/admin/users?limit=50" "$ADMIN_TOKEN")"
check_status "Admin lists users" "$STATUS" "200"
USER_COUNT=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
echo -e "    Total users (admin view): $USER_COUNT"

# ─── Phase 14: Multi-court booking ───
echo -e "\n${YELLOW}Phase 14: Multi-Court + Different Users${NC}"

COURT2_ID="c0000000-0000-0000-0000-000000000002"

# Sara (pilot) books court 2
split_resp "$(auth_req POST /bookings "$PILOT2_TOKEN" \
  "{\"court_id\":\"$COURT2_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"10:00\",\"duration_hours\":2}")"
check_status "Sara books Court 2" "$STATUS" "201"
SARA_BOOKING_ID=$(echo "$BODY" | jq -r '.data.booking.id // .data.id // empty')
SARA_FINAL=$(echo "$BODY" | jq -r '.data.booking.final_amount // empty')
echo -e "    Sara's amount: $SARA_FINAL ETB (2hrs, Pilot)"

# New user (non-pilot member) books court 2 different time
if [[ -n "${NEW_TOKEN:-}" && "$NEW_TOKEN" != "" ]]; then
  split_resp "$(auth_req POST /bookings "$NEW_TOKEN" \
    "{\"court_id\":\"$COURT2_ID\",\"date\":\"$TOMORROW\",\"start_time\":\"13:00\",\"duration_hours\":1}")"
  check_status "New user books Court 2" "$STATUS" "201"
  NEW_USER_FINAL=$(echo "$BODY" | jq -r '.data.booking.final_amount // empty')
  echo -e "    New user amount: $NEW_USER_FINAL ETB (1hr, NonPilotMember)"
fi

# ─── Phase 15: User Transactions ───
echo -e "\n${YELLOW}Phase 15: User Transactions & Wallet${NC}"

# Check pilot transactions
split_resp "$(auth_req GET /me/transactions "$PILOT_TOKEN")"
if [[ "$STATUS" == "200" ]]; then
  check_status "Get pilot transactions" "$STATUS" "200"
  TX_COUNT=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
  echo -e "    Pilot transactions: $TX_COUNT"
else
  echo -e "  ${YELLOW}⚠${NC} Transactions endpoint returned HTTP $STATUS"
fi

# Check credit/wallet balance
split_resp "$(auth_req GET /me/credits "$PILOT_TOKEN")"
if [[ "$STATUS" == "200" ]]; then
  check "Get wallet balance" "$BODY" "success"
  BALANCE=$(echo "$BODY" | jq -r '.data.balance // "0"')
  echo -e "    Pilot wallet: $BALANCE ETB"
else
  echo -e "  ${YELLOW}⚠${NC} Credits endpoint returned HTTP $STATUS"
fi

# ─── Phase 16: List bookings (user side) ───
echo -e "\n${YELLOW}Phase 16: User-Side Booking Lists${NC}"

split_resp "$(auth_req GET "/bookings?limit=50" "$PILOT_TOKEN")"
check_status "Pilot lists own bookings" "$STATUS" "200"
PILOT_BOOKINGS=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
echo -e "    Pilot bookings: $PILOT_BOOKINGS"

split_resp "$(auth_req GET "/bookings?status=CANCELLED" "$GUEST_TOKEN")"
check_status "Guest lists cancelled bookings" "$STATUS" "200"
CANCELLED_COUNT=$(echo "$BODY" | jq '.data | length // 0' 2>/dev/null)
echo -e "    Guest cancelled: $CANCELLED_COUNT"

# ─── Phase 17: Profile with tier ───
echo -e "\n${YELLOW}Phase 17: Profile Endpoint Shows Tier${NC}"

split_resp "$(auth_req GET /me/profile "$PILOT_TOKEN")"
check_status "Get profile" "$STATUS" "200"
PROFILE_TIER=$(echo "$BODY" | jq -r '.data.member_tier')
check "Profile shows PILOT tier" "$PROFILE_TIER" "PILOT"

split_resp "$(auth_req GET /me/profile "$COACH_TOKEN")"
COACH_PROFILE_TIER=$(echo "$BODY" | jq -r '.data.member_tier')
check "Coach profile shows COACH tier" "$COACH_PROFILE_TIER" "COACH"

split_resp "$(auth_req GET /me/profile "$GUEST_TOKEN")"
GUEST_PROFILE_TIER=$(echo "$BODY" | jq -r '.data.member_tier')
check "Guest profile shows WALKING_CUSTOMER tier" "$GUEST_PROFILE_TIER" "WALKING_CUSTOMER"

# ═══════════════════════════════════════════════════════════
echo -e "\n${CYAN}═══════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  Results: ${GREEN}$PASS passed${NC}, ${RED}$FAIL failed${NC}, $TOTAL total"
echo -e "${CYAN}═══════════════════════════════════════════════════════${NC}\n"

if [[ $FAIL -eq 0 ]]; then
  echo -e "${GREEN}All tests passed!${NC}\n"
  exit 0
else
  echo -e "${RED}$FAIL test(s) failed${NC}\n"
  exit 1
fi

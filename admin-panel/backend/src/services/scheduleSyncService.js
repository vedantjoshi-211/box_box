const ScheduledNotification = require('../models/ScheduledNotification');

const OPENF1_BASE = 'https://api.openf1.org/v1';

// Maps OpenF1 3-letter country codes (plus ISO-2 / fallback) to flag emojis
const COUNTRY_CODE_TO_FLAG = {
  BRN: '🇧🇭', BH: '🇧🇭',
  KSA: '🇸🇦', SA: '🇸🇦',
  AUS: '🇦🇺', AU: '🇦🇺',
  JPN: '🇯🇵', JP: '🇯🇵',
  CHN: '🇨🇳', CN: '🇨🇳',
  USA: '🇺🇸', US: '🇺🇸',
  CAN: '🇨🇦', CA: '🇨🇦',
  MON: '🇲🇨', MC: '🇲🇨',
  POR: '🇵🇹', PT: '🇵🇹',
  GBR: '🇬🇧', GB: '🇬🇧',
  AUT: '🇦🇹', AT: '🇦🇹',
  BEL: '🇧🇪', BE: '🇧🇪',
  HUN: '🇭🇺', HU: '🇭🇺',
  NED: '🇳🇱', NL: '🇳🇱',
  ITA: '🇮🇹', IT: '🇮🇹',
  ESP: '🇪🇸', ES: '🇪🇸',
  AZE: '🇦🇿', AZ: '🇦🇿',
  TUR: '🇹🇷', TR: '🇹🇷',
  SGP: '🇸🇬', SG: '🇸🇬',
  MEX: '🇲🇽', MX: '🇲🇽',
  BRA: '🇧🇷', BR: '🇧🇷',
  QAT: '🇶🇦', QA: '🇶🇦',
  UAE: '🇦🇪', AE: '🇦🇪',
  FRA: '🇫🇷', FR: '🇫🇷',
  GER: '🇩🇪', DE: '🇩🇪',
  ZAF: '🇿🇦', ZA: '🇿🇦',
  MYS: '🇲🇾', MY: '🇲🇾',
  IND: '🇮🇳', IN: '🇮🇳',
  KOR: '🇰🇷', KR: '🇰🇷',
  ARG: '🇦🇷', AR: '🇦🇷',
  THA: '🇹🇭', TH: '🇹🇭',
  VNM: '🇻🇳', VN: '🇻🇳',
  IDN: '🇮🇩', ID: '🇮🇩',
};

const COUNTRY_NAME_TO_FLAG = {
  bahrain: '🇧🇭',
  'saudi arabia': '🇸🇦',
  australia: '🇦🇺',
  japan: '🇯🇵',
  china: '🇨🇳',
  'united states': '🇺🇸',
  usa: '🇺🇸',
  canada: '🇨🇦',
  monaco: '🇲🇨',
  portugal: '🇵🇹',
  'united kingdom': '🇬🇧',
  uk: '🇬🇧',
  austria: '🇦🇹',
  belgium: '🇧🇪',
  hungary: '🇭🇺',
  netherlands: '🇳🇱',
  italy: '🇮🇹',
  spain: '🇪🇸',
  azerbaijan: '🇦🇿',
  turkey: '🇹🇷',
  singapore: '🇸🇬',
  mexico: '🇲🇽',
  brazil: '🇧🇷',
  qatar: '🇶🇦',
  'united arab emirates': '🇦🇪',
  uae: '🇦🇪',
  france: '🇫🇷',
  germany: '🇩🇪',
  'south africa': '🇿🇦',
  malaysia: '🇲🇾',
  india: '🇮🇳',
  thailand: '🇹🇭',
};

const getCountryFlag = ({ countryCode, countryName, meetingName } = {}) => {
  const code = String(countryCode || '').trim().toUpperCase();
  if (code && COUNTRY_CODE_TO_FLAG[code]) return COUNTRY_CODE_TO_FLAG[code];

  const cName = String(countryName || '').trim().toLowerCase();
  if (cName && COUNTRY_NAME_TO_FLAG[cName]) return COUNTRY_NAME_TO_FLAG[cName];

  const m = String(meetingName || '').toLowerCase();
  if (m.includes('bahrain')) return '🇧🇭';
  if (m.includes('saudi')) return '🇸🇦';
  if (m.includes('australian')) return '🇦🇺';
  if (m.includes('japanese')) return '🇯🇵';
  if (m.includes('chinese')) return '🇨🇳';
  if (m.includes('miami') || m.includes('las vegas') || m.includes('united states')) return '🇺🇸';
  if (m.includes('canadian')) return '🇨🇦';
  if (m.includes('monaco')) return '🇲🇨';
  if (m.includes('portuguese')) return '🇵🇹';
  if (m.includes('british')) return '🇬🇧';
  if (m.includes('austrian')) return '🇦🇹';
  if (m.includes('belgian')) return '🇧🇪';
  if (m.includes('hungarian')) return '🇭🇺';
  if (m.includes('dutch')) return '🇳🇱';
  if (m.includes('italian') || m.includes('emilia')) return '🇮🇹';
  if (m.includes('spanish') || m.includes('barcelona') || m.includes('madrid')) return '🇪🇸';
  if (m.includes('azerbaijan') || m.includes('baku')) return '🇦🇿';
  if (m.includes('turkish')) return '🇹🇷';
  if (m.includes('singapore')) return '🇸🇬';
  if (m.includes('mexican') || m.includes('mexico')) return '🇲🇽';
  if (m.includes('são paulo') || m.includes('sao paulo') || m.includes('brazil')) return '🇧🇷';
  if (m.includes('qatar')) return '🇶🇦';
  if (m.includes('abu dhabi')) return '🇦🇪';
  return '🏁';
};

const getActiveSeasonYear = (now = new Date()) => {
  const y = now.getUTCFullYear();
  return now.getUTCMonth() === 11 && now.getUTCDate() >= 14 ? y + 1 : y;
};

const isTestingOrInvalid = (meeting, session) => {
  if (!session || !session.session_key || !session.date_start) return true;
  if (session.is_cancelled === true || meeting?.is_cancelled === true) return true;
  const mName = String(meeting?.meeting_name || '').toLowerCase();
  const sName = String(session.session_name || '').trim();
  if (mName.includes('testing')) return true;
  if (/^day\s*\d+/i.test(sName)) return true;
  return false;
};

const buildAlertCopy = ({ meetingName, circuitName, sessionName, leadMinutes, countryCode, countryName }) => {
  const lead = leadMinutes === 0 ? 'NOW' : `in ${leadMinutes} min`;
  const gp = meetingName || 'Grand Prix';
  const circuit = circuitName ? ` at ${circuitName}` : '';
  const flag = getCountryFlag({ countryCode, countryName, meetingName: gp });
  const suffix = flag ? ` ${flag}` : '';
  const lower = String(sessionName || '').toLowerCase();

  if (lower === 'race') {
    return {
      title: leadMinutes === 0
        ? `LIGHTS OUT — ${gp}${suffix}`
        : `LIGHTS OUT ${lead.toUpperCase()} — ${gp}${suffix}`,
      body: `The ${gp}${circuit} starts ${lead}. Tap to open Race Hub.`,
      navigationRoute: '/race',
    };
  }
  if (lower.includes('sprint qualifying') || lower.includes('sprint shootout')) {
    return {
      title: `Sprint Qualifying ${lead} — ${gp}${suffix}`,
      body: `Sprint grid battle begins ${lead}${circuit}. Don't miss it!`,
      navigationRoute: '/schedule',
    };
  }
  if (lower === 'sprint') {
    return {
      title: `Sprint Race ${lead} — ${gp}${suffix}`,
      body: `The Sprint${circuit} gets underway ${lead}. Tap to view timings.`,
      navigationRoute: '/race',
    };
  }
  if (lower === 'qualifying') {
    return {
      title: `Qualifying ${lead} — ${gp}${suffix}`,
      body: `Pole position shootout starts ${lead}${circuit}.`,
      navigationRoute: '/schedule',
    };
  }
  return {
    title: `${sessionName} ${lead} — ${gp}${suffix}`,
    body: `${sessionName}${circuit} goes green ${lead}.`,
    navigationRoute: '/schedule',
  };
};

/**
 * Fetch meetings + sessions for a season from OpenF1 and upsert scheduled alerts.
 * - Uses a single batched lookup instead of per-session DB queries.
 * - Preserves sent/sending/paused/skipped alerts and custom title/body text.
 * - Shifts scheduledFor automatically on upstream FIA time changes unless admin
 *   explicitly pinned a custom exact timestamp (isTimeCustomized: true).
 */
const syncSeasonSchedule = async ({ year, leadMinutes = 10, createdBy = 'system' } = {}) => {
  const safeYear = Number(year) || getActiveSeasonYear();
  const parsedLead =
    leadMinutes === undefined || leadMinutes === null || leadMinutes === ''
      ? 10
      : Number(leadMinutes);
  const safeLead = Number.isFinite(parsedLead)
    ? Math.max(0, Math.min(1440, Math.round(parsedLead)))
    : 10;

  const [meetingsRes, sessionsRes] = await Promise.all([
    fetch(`${OPENF1_BASE}/meetings?year=${safeYear}`, { signal: AbortSignal.timeout(15000) }),
    fetch(`${OPENF1_BASE}/sessions?year=${safeYear}`, { signal: AbortSignal.timeout(15000) }),
  ]);

  if (!meetingsRes.ok || !sessionsRes.ok) {
    throw new Error(`OpenF1 API error (meetings ${meetingsRes.status}, sessions ${sessionsRes.status})`);
  }

  const meetings = await meetingsRes.json();
  const sessions = await sessionsRes.json();

  if (!Array.isArray(meetings) || !Array.isArray(sessions)) {
    throw new Error('OpenF1 returned an unexpected payload');
  }

  const meetingMap = new Map();
  for (const m of meetings) {
    if (m && m.meeting_key != null) {
      meetingMap.set(m.meeting_key, m);
    }
  }

  const now = new Date();
  let created = 0;
  let updated = 0;
  let skipped = 0;

  // Skip any pending OpenF1 sessions that got cancelled upstream
  const cancelledKeys = [];
  const validSessionKeys = [];
  for (const s of sessions) {
    const meeting = meetingMap.get(s.meeting_key);
    if (s?.is_cancelled === true || meeting?.is_cancelled === true) {
      if (s.session_key != null) cancelledKeys.push(s.session_key);
      continue;
    }
    if (!isTestingOrInvalid(meeting, s)) {
      validSessionKeys.push(s.session_key);
    }
  }
  if (cancelledKeys.length > 0) {
    await ScheduledNotification.updateMany(
      { sessionKey: { $in: cancelledKeys }, status: 'pending' },
      { $set: { status: 'skipped', errorMessage: 'Session cancelled on OpenF1' } }
    );
  }

  // Single batched query for all existing records for this season
  const existingDocs = await ScheduledNotification.find({
    sessionKey: { $in: validSessionKeys },
  });
  const existingMap = new Map();
  for (const doc of existingDocs) {
    existingMap.set(doc.sessionKey, doc);
  }

  const toInsert = [];

  for (const session of sessions) {
    const meeting = meetingMap.get(session.meeting_key);
    if (isTestingOrInvalid(meeting, session)) {
      skipped++;
      continue;
    }

    const sessionStart = new Date(session.date_start);
    if (Number.isNaN(sessionStart.getTime())) {
      skipped++;
      continue;
    }

    const existing = existingMap.get(session.session_key);

    if (!existing) {
      const scheduledFor = new Date(sessionStart.getTime() - safeLead * 60 * 1000);
      // Do not create alerts for sessions already in the past
      if (scheduledFor <= now) {
        skipped++;
        continue;
      }

      const meetingName = meeting?.meeting_name || session.country_name || 'Grand Prix';
      const circuitName = session.circuit_short_name || meeting?.circuit_short_name || '';
      const copy = buildAlertCopy({
        meetingName,
        circuitName,
        sessionName: session.session_name,
        leadMinutes: safeLead,
        countryCode: meeting?.country_code || session.country_code,
        countryName: meeting?.country_name || session.country_name,
      });

      toInsert.push({
        title: copy.title,
        body: copy.body,
        navigationRoute: copy.navigationRoute,
        source: 'openf1',
        season: safeYear,
        meetingKey: session.meeting_key,
        meetingName,
        circuitName,
        sessionKey: session.session_key,
        sessionName: session.session_name,
        sessionType: session.session_type,
        sessionStartUtc: sessionStart,
        leadMinutes: safeLead,
        scheduledFor,
        isCustomized: false,
        isTimeCustomized: false,
        status: 'pending',
        sentBy: createdBy,
      });
      continue;
    }

    // Never touch already sent, sending, paused, or skipped alerts
    if (existing.status !== 'pending') {
      skipped++;
      continue;
    }

    const startChanged = existing.sessionStartUtc?.getTime() !== sessionStart.getTime();
    let dirty = false;

    if (startChanged) {
      existing.sessionStartUtc = sessionStart;
      dirty = true;
    }

    // Recompute scheduledFor when session start shifted and admin didn't pin an exact timestamp
    if (!existing.isTimeCustomized) {
      const effectiveLead =
        Number.isFinite(existing.leadMinutes) ? existing.leadMinutes : safeLead;
      const nextScheduledFor = new Date(sessionStart.getTime() - effectiveLead * 60 * 1000);
      if (existing.scheduledFor?.getTime() !== nextScheduledFor.getTime()) {
        existing.scheduledFor = nextScheduledFor;
        dirty = true;
      }
    }

    // Refresh title/body with latest copy (e.g. country flag) for uncustomized pending alerts
    if (!existing.isCustomized) {
      const effectiveLead =
        Number.isFinite(existing.leadMinutes) ? existing.leadMinutes : safeLead;
      const copy = buildAlertCopy({
        meetingName: meeting?.meeting_name || existing.meetingName || session.country_name || 'Grand Prix',
        circuitName: session.circuit_short_name || meeting?.circuit_short_name || existing.circuitName || '',
        sessionName: session.session_name || existing.sessionName,
        leadMinutes: effectiveLead,
        countryCode: meeting?.country_code || session.country_code,
        countryName: meeting?.country_name || session.country_name,
      });
      if (existing.title !== copy.title) {
        existing.title = copy.title;
        dirty = true;
      }
      if (existing.body !== copy.body) {
        existing.body = copy.body;
        dirty = true;
      }
    }

    if (dirty) {
      await existing.save();
      updated++;
    } else {
      skipped++;
    }
  }

  if (toInsert.length > 0) {
    await ScheduledNotification.insertMany(toInsert, { ordered: false });
    created = toInsert.length;
  }

  return {
    year: safeYear,
    leadMinutes: safeLead,
    created,
    updated,
    skipped,
  };
};

module.exports = {
  getActiveSeasonYear,
  getCountryFlag,
  syncSeasonSchedule,
  buildAlertCopy,
  isTestingOrInvalid,
};

# Service Level Agreements (SLAs)

## 1. Response Time Guarantees

Response time is measured from the moment a support ticket is created or a support request is received through any official channel.

### Professional Tier Response Times

| Severity | Response Time | Measurement Window | Escalation Path |
|----------|---------------|-------------------|-----------------|
| Critical | 2 hours | 24/7 | Dedicated contact → Support manager |
| High | 4 hours | Business hours (Mon-Fri 9AM-6PM UTC) | Dedicated contact → Support manager |
| Medium | 1 business day | Business hours | Support queue |
| Low | 2 business days | Business hours | Support queue |

**Business Hours:** Monday-Friday, 9:00 AM to 6:00 PM UTC (excluding holidays)

### Enterprise Tier Response Times

| Severity | Response Time | Measurement Window | Escalation Path |
|----------|---------------|-------------------|-----------------|
| Critical | 30 minutes | 24/7 | Dedicated engineer → Engineering manager → VP |
| High | 2 hours | 24/7 | Dedicated engineer → Engineering manager |
| Medium | 4 hours | 24/7 | Dedicated engineer → Support manager |
| Low | 1 business day | Business hours | Support queue |

### Premium Tier Response Times

| Severity | Response Time | Measurement Window | Escalation Path |
|----------|---------------|-------------------|-----------------|
| Critical | 15 minutes | 24/7 | On-call engineer → Incident commander → VP |
| High | 1 hour | 24/7 | On-call engineer → Incident commander |
| Medium | 2 hours | 24/7 | On-call engineer → Engineering manager |
| Low | 1 business day | Business hours | Support queue |

---

## 2. Resolution Time Targets

Resolution time is measured from ticket creation to closure. A resolution is defined as either:
- **Fix Deployment:** A permanent fix is deployed to production
- **Workaround Provided:** A documented workaround is provided and verified with the customer
- **Issue Closed:** Customer confirms the issue is resolved or cannot be reproduced

### Professional Tier Resolution Targets

| Severity | Target Resolution Time | Extension Policy |
|----------|------------------------|-------------------|
| Critical | 24 hours or workaround | 48 hours max before escalation |
| High | 72 hours | 1 week for complex issues |
| Medium | 1 week | 2 weeks for investigation |
| Low | 2 weeks | As needed, lowest priority |

### Enterprise Tier Resolution Targets

| Severity | Target Resolution Time | Extension Policy |
|----------|------------------------|-------------------|
| Critical | 4 hours or workaround | 24 hours max before escalation |
| High | 24 hours | 48 hours for complex issues |
| Medium | 2 days | 1 week for investigation |
| Low | 1 week | As needed |

### Premium Tier Resolution Targets

| Severity | Target Resolution Time | Extension Policy |
|----------|------------------------|-------------------|
| Critical | 2 hours or immediate workaround | 4 hours max before escalation |
| High | 8 hours | 24 hours for complex issues |
| Medium | 1 day | 3 days for investigation |
| Low | 2 days | As needed |

---

## 3. Uptime Guarantees

### Infrastructure Uptime Commitment

Fedora-Pop guarantees the following uptime for infrastructure services:

- **Package Repository:** 99.95% monthly uptime
- **Support Portal:** 99.9% monthly uptime
- **Documentation Site:** 99.9% monthly uptime
- **Build Infrastructure:** 99.5% uptime for build jobs

**Measurement Period:** Calendar month (UTC)

**Exclusions from SLA:**
- Scheduled maintenance (announced 7 days in advance)
- Force majeure events (natural disasters, etc.)
- DDoS attacks (covered under separate incident response)
- Customer-induced issues
- Third-party service failures

### Customer System Support Commitments

Fedora-Pop does not guarantee uptime for customer-deployed systems. However:

- **Professional Tier:** Consultation on high-availability architectures
- **Enterprise Tier:** Design and implementation support for 99.9% uptime targets
- **Premium Tier:** Managed services option with uptime guarantees (custom SLA)

---

## 4. Security Update Policy

### Security Vulnerability Response Process

1. **Vulnerability Reported**
   - Internal report or external disclosure
   - Severity assessment within 24 hours

2. **Assessment Phase (24-48 hours)**
   - Determine impact on Fedora-Pop
   - Identify affected versions
   - Develop fix or mitigation strategy

3. **Fix Development (severity-dependent)**
   - Critical: 48 hours
   - High: 1 week
   - Medium: 2 weeks
   - Low: Next release cycle

4. **Testing & QA (24-48 hours)**
   - Comprehensive testing on all supported variants
   - Regression testing
   - Performance verification

5. **Deployment & Disclosure**
   - Security update released
   - Security advisory published
   - Notification to all Enterprise/Premium customers

### Security Update Deployment Timeline

**Critical Vulnerabilities (CVSS ≥9.0):**
- Professional Tier: Within 1 week of fix completion
- Enterprise Tier: Within 72 hours of fix completion
- Premium Tier: Expedited, within 24 hours
- Automatic deployment available for Enterprise/Premium

**High Vulnerabilities (CVSS 7.0-8.9):**
- Professional Tier: Within 2 weeks
- Enterprise Tier: Within 1 week
- Premium Tier: Within 72 hours
- Recommended automatic deployment

**Medium Vulnerabilities (CVSS 4.0-6.9):**
- Professional Tier: Within 1 month
- Enterprise Tier: Within 2 weeks
- Premium Tier: Within 1 week
- Monthly cumulative updates recommended

**Low Vulnerabilities (CVSS <4.0):**
- Included in next regular maintenance release
- No expedited deployment unless requested

### Zero-Day Security Process

1. **Embargoed Coordination (Pre-disclosure):**
   - Enterprise/Premium customers notified of incoming security update
   - Testing environment access provided if needed

2. **Coordinated Disclosure Date:**
   - Fix released simultaneously with public disclosure
   - Critical vulnerabilities: same-day availability
   - Automated deployment initiated for Premium tier

3. **Post-Disclosure Support:**
   - Dedicated support channel for security-related questions
   - 24/7 availability for Enterprise/Premium customers

### Supported Versions Security Coverage

- **LTS Versions:** 5 years of security updates
- **Standard Versions:** 3 years of security updates
- **Interim Versions:** 9 months (until next LTS/Standard)
- **End of Life:** No security updates provided

Security updates are released through:
- Official package repository
- Automated update notifications
- Security advisory mailing list
- Support portal announcements

---

## 5. Bug Fix & Feature Commitment

### Critical Bugs (System Crashes, Data Loss, Security)

**Professional Tier:**
- Hotfix with workaround: 48 hours
- Permanent fix: Next update cycle
- Backport to previous version: If still supported

**Enterprise Tier:**
- Hotfix with workaround: 24 hours
- Permanent fix: Next update cycle
- Backport to 2 previous versions

**Premium Tier:**
- Hotfix: Same-day deployment option
- Permanent fix: Next update cycle
- Backport to 3 previous versions

### High-Priority Bugs (Significant Functionality Impact)

**Professional Tier:**
- Targeted for next regular update (1-2 weeks)

**Enterprise Tier:**
- Targeted for next update (1 week)
- Expedited patch possible if critical enough

**Premium Tier:**
- Targeted for next update (3-5 days)
- Expedited patch available on request

### Medium-Priority Bugs (Minor Impact)

**Professional Tier:**
- Included in next regular release

**Enterprise Tier:**
- Included in next update (2 weeks target)

**Premium Tier:**
- Included in next update (1 week target)

### Feature Requests

**Professional Tier:**
- Reviewed for inclusion in quarterly planning
- Prioritized based on community demand

**Enterprise Tier:**
- Dedicated consultation on feature feasibility
- Priority consideration in release planning
- Possible custom development option

**Premium Tier:**
- 400 hours/year custom development included
- Direct engineering team involvement
- Priority in feature queue

---

## 6. Escalation Procedures

### Professional Tier Escalation

**Level 1 - Initial Support**
- Support technician
- Target resolution time: See response/resolution SLAs
- Contact: support-professional@fedora-pop.dev

**Level 2 - Escalation** (triggered by customer or if Level 1 cannot resolve)
- Senior support engineer
- Triggered after: 50% of resolution target time elapsed
- Notification: Automatic, customer contacted
- Escalation time: 1 business day

**Level 3 - Engineering Escalation** (for unresolved L2 issues)
- Product engineering team
- Triggered after: 90% of resolution target time elapsed
- Notification: Automatic + customer call
- Escalation time: Within 24 hours
- Escalation contact: support-manager@fedora-pop.dev

### Enterprise Tier Escalation

**Level 1 - Dedicated Engineer**
- Assigned support engineer
- Target resolution time: See SLAs
- Contact: Dedicated email/phone

**Level 2 - Engineering Manager** (triggered after 50% of resolution time)
- Engineering team manager
- Automatic escalation
- Technical review and resource allocation
- Escalation time: Immediate

**Level 3 - Director/VP Level** (triggered after 90% of resolution time for Critical/High)
- Engineering director or VP
- Executive review
- Resource prioritization
- Escalation time: Immediate
- Escalation contact: Dedicated account manager

**Level 4 - Executive Leadership** (Critical issues unresolved after 110% of target)
- VP of Engineering / CTO
- Root cause analysis
- Resource mobilization
- Contact: Account manager + escalation hotline

### Premium Tier Escalation

**Level 1 - Incident Commander**
- On-call engineer
- Target resolution time: Per SLA
- Contact: Dedicated phone line + Slack

**Level 2 - Incident Response Team** (after 25% of resolution time)
- Senior engineers + incident manager
- Automatic escalation
- War room coordination
- Full resource allocation

**Level 3 - Engineering Leadership** (after 50% of resolution time for Critical)
- VP + Director level
- Executive decision making
- Cross-team coordination
- Contact: Escalation hotline + executive VP

**Level 4 - Executive War Room** (Critical issues after 75% of target)
- C-level involvement
- Company-wide resource mobilization
- Direct executive communication
- Contact: Account manager + CEO office

---

## 7. SLA Credits & Remedies

### Credit Calculation

**Professional Tier:**
- Miss SLA by <50%: 5% monthly credit
- Miss SLA by 50-100%: 10% monthly credit
- Miss SLA by >100%: 20% monthly credit

**Enterprise Tier:**
- Miss SLA by <50%: 10% monthly credit
- Miss SLA by 50-100%: 20% monthly credit
- Miss SLA by >100%: 30% monthly credit

**Premium Tier:**
- Miss SLA by <50%: 15% monthly credit
- Miss SLA by 50-100%: 30% monthly credit
- Miss SLA by >100%: 50% monthly credit

### Credit Application

- Credits applied to next month's invoice
- Maximum monthly credit: 50% of monthly fees
- Credits not redeemable as cash refunds
- Automatic application (no request required)

### Additional Remedies (Premium Tier Only)

For repeated SLA misses (>3 times in 90 days):
- Executive review meeting required
- Remediation plan development
- Service enhancement options
- Potential fee reduction negotiation

---

## 8. Maintenance Windows

### Scheduled Maintenance Notifications

- **Announced:** 7 days in advance (minimum)
- **Window Duration:** Maximum 4 hours
- **Frequency:** Monthly maximum (bundled when possible)
- **Communication:** Email notification + support portal + status page

### Preferred Maintenance Windows (UTC)

- **Primary:** Saturday 02:00-06:00 UTC
- **Secondary:** Sunday 02:00-06:00 UTC
- **Last Resort:** Weekday 22:00-02:00 UTC

### Emergency Maintenance (Unplanned)

- **Critical Security Issues:** Immediate deployment
- **System Failure:** Immediate repair (no announcement possible)
- **Notification:** Sent within 1 hour of maintenance start
- **Updates:** Provided every 30 minutes via status page

### Maintenance Impact Policy

- **Professional Tier:** Repository/portal only (customer systems unaffected)
- **Enterprise Tier:** Coordination available for critical deployments
- **Premium Tier:** Maintenance scheduled around customer critical times

---

## 9. Issue Resolution Procedures

### Issue Lifecycle

1. **Created:** Ticket opened with severity assessment
2. **Assigned:** Routed to appropriate support tier
3. **Acknowledged:** Confirmation within response time SLA
4. **Investigating:** Work begins on root cause analysis
5. **In-Progress:** Customer updated with status
6. **Resolved:** Fix deployed or workaround provided
7. **Verification:** Customer confirms resolution
8. **Closed:** Ticket closed with documentation

### Status Updates

**Professional Tier:**
- Critical: Daily updates
- High: Every 2 days
- Medium: Weekly
- Low: Every 2 weeks

**Enterprise Tier:**
- Critical: Every 2 hours
- High: Every 4 hours
- Medium: Every 2 days
- Low: Weekly

**Premium Tier:**
- Critical: Every 30 minutes
- High: Every hour
- Medium: Every 2 hours
- Low: Daily

---

## 10. Service Credits Limitations

### SLA Credits Not Applicable To:

- Violations caused by customer actions
- Failures of customer-provided resources
- Third-party service failures
- Force majeure events (war, natural disasters, pandemics)
- DDoS attacks or malicious activity
- Issues with unsupported versions
- Support requests beyond contract scope

### Maximum Annual Credits

- **Professional Tier:** Maximum 50% of annual fees
- **Enterprise Tier:** Maximum 50% of annual fees
- **Premium Tier:** Maximum 50% of annual fees + service enhancements

---

## 11. Service Review & Reporting

### Monthly Service Reports

**Professional Tier:**
- Availability metrics
- Ticket statistics
- Performance summary
- Next month recommendations

**Enterprise Tier:**
- Detailed availability reports
- Root cause analyses of incidents
- Performance trends
- Optimization recommendations
- Quarterly business review (in-person recommended)

**Premium Tier:**
- Executive summary
- Detailed incident analysis
- Performance benchmarking
- Strategic recommendations
- Executive steering committee (monthly)

### Annual Service Assessment

All tiers receive annual service review including:
- Year-over-year performance comparison
- Lessons learned from incidents
- Recommended improvements
- Contract renewal discussion
- Budget planning for next year

---

## 12. Contacts & Escalation

### Support Channels

**Professional & Enterprise:**
- Email: support-professional@fedora-pop.dev
- Portal: https://support.fedora-pop.dev
- Phone: Available upon request

**Premium:**
- 24/7 Hotline: (XXX) XXX-XXXX
- Dedicated Slack: fedora-pop-premium-support
- Executive Contact: Account Manager (direct email/phone)

### Escalation Contacts

- Support Manager: support-manager@fedora-pop.dev
- Engineering Manager: engineering-manager@fedora-pop.dev
- VP of Engineering: vp-engineering@fedora-pop.dev
- Sales/Account Management: accounts@fedora-pop.dev

---

## 13. SLA Acknowledgments

By subscribing to Fedora-Pop support services, customers acknowledge:

1. SLAs represent best-effort commitments, not guarantees
2. Credits are the sole remedy for SLA violations
3. Emergency situations may exceed normal SLAs
4. Service modifications may occur with 30 days notice
5. Historical performance does not guarantee future results
6. Fedora-Pop reserves right to modify SLAs annually with notice

---

**Last Updated:** 2026-12-06  
**Version:** 1.0  
**Status:** Production Ready

**Review Schedule:** Quarterly  
**Next Review:** 2027-Q1

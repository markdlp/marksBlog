---
title: "Where Athens Mobility Data Comes From"
date: 2026-12-09
lastmod: 2026-12-09
slug: "where-athens-mobility-data-comes-from"
draft: true
description: "An overview of the Athens Mobility Observatory and the Greek, European, and street-level data sources that anchor this series on car dependency."
summary: "Before analyzing specific streets and policies, here is where the evidence comes from—starting with the Athens Mobility Observatory (NTUA) and spanning public agencies, European benchmarks, and open street-level data."
tags: ["urbanism", "car-dependency", "athens", "mobility-data", "open-data"]
categories: ["Urbanism"]
series: ["Reclaiming the City"]
series_order: 2
heroStyle: "thumbAndBackground"
# Featured image: drop a prepared featured.jpg or featured.png into this bundle folder
---

{{< lead >}}
Advocating for better streets takes more than strong opinions—it takes credible, verifiable data. Before diving into individual corridors and policy proposals, this post lays out the observatories, agencies, and street-level sources this series will draw from.
{{< /lead >}}

{{< alert "circle-info" >}}
**Living Reference:** This post serves as the source hub for the *Reclaiming the City* series. As new datasets, reports, and links are added in future articles, I will keep this directory updated (check the updated date above).
{{< /alert >}}

In [Part 1]({{< ref "/posts/reclaiming-the-city/2024-12-25-cars-arent-the-problem-car-dependency-is" >}}), I laid out the human case against car dependency in Athens. To persuade local decision-makers and inform fellow citizens, every claim that follows needs solid footing.

To keep the evidence organized and transparent, I group my sources across **four institutional tiers**—from academic research observatories and Greek public agencies to European benchmarks and open street-level documentation:

{{< mermaid >}}
flowchart TD
    T1["Tier 1: Academic & Research Observatories<br/>(Athens Mobility Observatory / NTUA, research labs)"]
    T2["Tier 2: Greek Public & Municipal Agencies<br/>(ELSTAT, OASA, Municipality of Athens, Region of Attica, Traffic Police)"]
    T3["Tier 3: European & International Bodies<br/>(EEA, Eurostat, ITF-OECD, WHO, ECF)"]
    T4["Tier 4: Open, Crowdsourced & Street-Level<br/>(OpenStreetMap, community sensors, cycling POV & photos)"]

    HUB["Series Evidence Base<br/>(Charts, Diagrams & Policy Analysis)"]

    T1 --> HUB
    T2 --> HUB
    T3 --> HUB
    T4 --> HUB
{{< /mermaid >}}

---

## Tier 1: Academic & Research Observatories

### The Athens Mobility Observatory (AMOB — NTUA)

The centerpiece of local mobility research in Attica is the **Athens Mobility Observatory (AMOB)**, operated by the Department of Transportation Planning and Engineering at the **National Technical University of Athens (NTUA)**.

<!-- TODO: Add direct link to the Athens Mobility Observatory portal and key reports you plan to cite -->

Rather than relying on a single dataset, the observatory synthesizes urban mobility indicators across Athens by combining:

- **Official public statistics & transit records** (feeding in demographic, transit, and safety baselines).
- **Road network & traffic speed data** (tracking congestion, travel times, and speed profiles across primary corridors such as Kifissos and central avenues via mapping APIs and spatial networks).
- **Micromobility & private operator partnerships** (aggregated trip, distance, and active-mobility usage trends).
- **Primary NTUA field research & commuter surveys** (speed observations, traffic counts, behavioral surveys, and targeted studies on cycling, walking, and road safety).

**What I plan to extract from AMOB:**
- <!-- TODO: e.g., baseline average speeds & congestion trends on major corridors -->
- <!-- TODO: e.g., commuter mode-share and stated-preference survey findings -->
- <!-- TODO: e.g., road safety and bus-lane/active-mobility studies -->

### Other Academic & Technical Associations

- **Hellenic Institute of Transportation Engineers (SES)** — technical conferences, urban mobility white papers, and position statements on Athens street design.
- <!-- TODO: Add any additional NTUA labs, University of Thessaly / Aristotle University studies, or Greek urban planning papers -->

---

## Tier 2: Greek Public & Municipal Agencies

Official national, regional, and municipal bodies publish the statutory figures that local government already recognizes and operates on:

- **Hellenic Statistical Authority (ELSTAT):** National and regional census figures, vehicle fleet registrations, household demographics, and macro transport indicators.
- **Athens Urban Transport Organization (OASA):** Public transit network structure, schedules, fleet statistics, ridership updates, and GTFS transit feeds.
- **Municipality of Athens & Region of Attica:** Municipal Sustainable Urban Mobility Plans (SUMPs), spatial frameworks such as **Walkable Athens**, infrastructure tenders, and regional transport strategies.
- **Hellenic Traffic Police:** Official road collision, injury, and fatality records across Attica.
- **Diavgeia (Public Transparency Portal):** Published municipal and regional spending decisions—essential for tracking how public funds are allocated between road projects, transit, and pedestrian or cycling infrastructure.

<!-- TODO: Expand each agency with specific report URLs or datasets as you collect them -->

---

## Tier 3: European & International Organizations

Local data becomes far more compelling when benchmarked against peer European cities using standardized methodologies:

- **European Environment Agency (EEA):** Air quality monitoring stations across Athens (especially nitrogen dioxide and particulate matter), urban noise mapping, and annual European air-quality rankings.
- **Eurostat:** Standardized EU comparisons for passenger car ownership per 1,000 inhabitants, modal split, and urban transport indicators.
- **International Transport Forum (ITF-OECD) & World Health Organization (WHO):** Research linking urban transport design to road fatalities, public health costs, and economic productivity.
- **European Cyclists' Federation (ECF) & Peer City Case Studies:** Concrete evidence from European capitals (such as Paris, Ljubljana, Seville, and Amsterdam) showing how reallocating street space works in practice.

<!-- TODO: Add specific EEA station links / Eurostat dataset codes you will pull into Chart.js visuals -->

---

## Tier 4: Open, Crowdsourced & Street-Level Sources

Institutional numbers explain the macro picture; open spatial datasets and first-person street documentation ground those numbers in daily life:

- **OpenStreetMap (OSM):** Open geospatial road, sidewalk, intersection, and bike-lane geometry for mapping street allocation and connectivity across Athens neighborhoods.
- **Community & Open Environmental Data:** Citizen-maintained air quality sensors, local urbanism/cycling advocacy groups, and open mobility datasets.
- **First-Person Street Documentation (Photos & Cycling POV):** My own street-level photography and first-person cycling videos from riding across Athens, paired with the official metrics above to illustrate how policy decisions feel at street level.

<!-- TODO: Link to specific local Athens cycling/pedestrian advocacy orgs or open sensor networks you follow -->

---

## Source Directory

A quick-reference catalog of the organizations above. I will keep adding direct links, dataset names, and update frequencies here as the series grows.

| Tier | Organization | Primary Data & Metrics | Access / Format | Planned Use in Series |
|---|---|---|---|---|
| **1. Observatory** | Athens Mobility Observatory (AMOB / NTUA) | Traffic speeds, congestion, field counts, commuter surveys, micromobility trends | Web portal, reports, academic papers | Baseline mobility metrics & congestion context |
| **1. Technical** | Hellenic Institute of Transportation Engineers (SES) | Transport engineering studies & policy briefs | Reports & conference proceedings | Technical grounding for street-design proposals |
| **2. Greek Public** | ELSTAT | Vehicle fleet, census, commuting & demographic data | Open tables (XLS/CSV/PDF) | Car ownership growth & modal baselines |
| **2. Greek Public** | OASA | Transit routes, schedules, ridership & network coverage | Reports, open GTFS feeds | Public transit capacity & coverage analysis |
| **2. Greek Public** | Municipality of Athens / Region of Attica | SUMPs, Walkable Athens spatial data, local projects | Municipal portals & PDF plans | Local policy commitments vs. delivery |
| **2. Greek Public** | Hellenic Traffic Police | Road crashes, injuries, fatalities | Periodic statistical bulletins | Street safety & vulnerable road user risk |
| **2. Greek Public** | Diavgeia | Public infrastructure budgets & contracts | Public transparency portal | Comparing car vs. transit/active-mobility spending |
| **3. European** | European Environment Agency (EEA) | NO2, PM2.5/PM10 air pollution, urban noise | Open API & web dashboards | Air quality & health-cost charts |
| **3. European** | Eurostat | EU motorization rates, modal split | Open database & API | Benchmarking Athens against EU peers |
| **3. International** | ITF-OECD / WHO / ECF | Health economics, road safety, cycling benchmarks | Reports & comparative datasets | Policy evidence & peer-city blueprints |
| **4. Open & Street** | OpenStreetMap (OSM) | Street geometry, crossings, bike lanes | Open vector data / Overpass API | Neighborhood maps & connectivity diagrams |
| **4. Open & Street** | Personal Field Documentation | Street photos & POV cycling video clips | Bundled photos & YouTube embeds | Ground-truthing data at human scale |

---

## What Comes Next

With the data landscape mapped out, the next entry in the series will put these sources to work—starting with concrete numbers, charts, and street-level visuals from Athens.

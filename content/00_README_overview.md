# Hagaha Janaasada — Islamic Funeral Guide
## Phase 1: Content Research Document (Shafi'i Madhhab)

> **STATUS: DRAFT — NOT YET SCHOLAR-APPROVED.**
> Nothing in this document is approved for publication. Every step is marked with a verification status. Only a qualified Shafi'i scholar can change it to *Approved*.
> The researcher (AI-assisted) did **not** invent any ruling. Where something could not be confirmed with confidence, it is marked 🔴 or 🟡 for the scholar to settle.

---

## 1. Document map

| File | Section | Step ID prefix |
|---|---|---|
| `01_preparation.md` | 1. Preparing the deceased (before and right after death) | `prep_` |
| `02_equipment.md` | 2. Washing equipment | `equip_` |
| `03_washing_male.md` | 3. Washing a deceased male | `wash_m_` |
| `04_washing_female.md` | 4. Washing a deceased female | `wash_f_` |
| `05_shrouding_male.md` | 5. Shrouding a deceased male | `kafan_m_` |
| `06_shrouding_female.md` | 6. Shrouding a deceased female | `kafan_f_` |
| `07_janazah_prayer.md` | 7. The Janazah prayer | `salah_` |
| `08_supplications.md` | 8. Authentic funeral supplications | `dua_` |
| `09_exceptions_and_differences.md` | Special cases + male/female comparison | `exc_` |
| `10_scholar_review_register.md` | All open questions for the scholar, in one list | `rev_` |

Step IDs are stable keys. The app's localisation files should use them (e.g. `wash_m_06.title.so`).

---

## 2. Field structure for every step

Every step uses the same fields, so it can later be turned into JSON/ARB localisation files without rewriting:

| Field | Meaning |
|---|---|
| `id` | Stable key (e.g. `wash_m_06`) |
| `step` | Order number in the section |
| `title.ar / title.so / title.en` | Title in each language |
| `ruling` | Islamic ruling (see legend below) |
| `description.ar / .so / .en` | What to do and how |
| `equipment` | Items needed (refers to `equip_` IDs) |
| `dua` | Arabic text with full tashkeel + Somali + English meaning (if any) |
| `references` | Qur'an, Hadith, Shafi'i books |
| `illustration` | Suggested educational picture (always modest — see rule below) |
| `verification` | Scholar status |

**Illustration rule (applies to all steps):** never show the awrah or a realistic body. Use simple outline figures, a figure fully covered by a sheet, hands-only close-ups, or icons. Female-section illustrations should be drawn so they can be shown to women-only audiences if the scholar advises.

---

## 3. Ruling legend

> **Note on Shafi'i terminology:** in Shafi'i usul, *Sunnah, Mandub, Mustahabb* and *Tatawwu'* mean the same thing (an act that is rewarded if done and not sinful if left). To meet the app's need to distinguish them, this document uses **Sunnah** for acts with a direct Prophetic text, and **Mustahabb** for acts the Shafi'i jurists recommend by inference or practice. The scholar may merge these two labels.

| Label | Arabic | Somali | English meaning |
|---|---|---|---|
| **FK** | فَرْضُ كِفَايَةٍ | Fard Kifaayo (waajib bulsheed) | Communal obligation: if some do it, the rest are freed; if no one does it, all who knew are sinful |
| **W** | وَاجِبٌ / رُكْنٌ / شَرْطٌ | Waajib / Rukun / Shardi | Obligatory part or condition — the act is invalid without it |
| **S** | سُنَّةٌ | Sunno | Recommended, with a direct Prophetic text |
| **M** | مُسْتَحَبٌّ | La jecel yahay (Mustaxab) | Recommended by the Shafi'i jurists |
| **J** | جَائِزٌ / مُبَاحٌ | Bannaan (la oggol yahay) | Permissible |
| **K** | مَكْرُوهٌ | Makruuh (la neceb yahay) | Disliked, not sinful |
| **H** | حَرَامٌ | Xaaraan | Forbidden |
| **D** | مَسْأَلَةٌ خِلَافِيَّةٌ | Arrin khilaaf leh | Disputed — needs the scholar's choice |

## 4. Verification legend

| Mark | Meaning | Action for the scholar |
|---|---|---|
| 🟢 | **Established** — the core of this step is explicit in standard Shafi'i texts | Confirm wording and approve |
| 🟡 | **Confirm detail** — the step is sound, but a detail (wording, order, hadith grade, modern application) needs checking | Check the flagged detail |
| 🔴 | **Scholar decision required** — internal Shafi'i disagreement, weak hadith, or modern issue | Choose the position the app will teach |
| ✅ | **Approved** — only the scholar sets this | — |

At present **no step is ✅**.

---

## 5. Sources used

### Qur'an
Arabic Qur'anic text in this document must, before publishing, be replaced by text copied from a verified digital mushaf (e.g. King Fahd Glorious Qur'an Printing Complex, or Tanzil.net Uthmani text). Typing errors in Qur'anic text are not acceptable in the app.

### Hadith collections
Ṣaḥīḥ al-Bukhārī · Ṣaḥīḥ Muslim · Sunan Abī Dāwūd · Jāmiʿ al-Tirmidhī · Sunan al-Nasāʾī · Sunan Ibn Mājah · Musnad Aḥmad · al-Mustadrak (al-Ḥākim).

> Hadith numbers are **deliberately not given** in this draft, to avoid mismatches between printed editions. Before approval, the reviewer should add numbers from one named edition (recommended: the Fuʾād ʿAbd al-Bāqī numbering for Muslim and Ibn Mājah, and the standard al-Bukhārī numbering).

### Shafi'i jurisprudence books
| Book | Author | Use |
|---|---|---|
| *Matn Abī Shujāʿ* (al-Ghāya wa al-Taqrīb) | Abū Shujāʿ al-Aṣfahānī | Basic list of duties to the deceased |
| *Fatḥ al-Qarīb al-Mujīb* | Ibn Qāsim al-Ghazzī | Commentary on the above |
| *Safīnat al-Najāʾ* | Sālim ibn Sumayr al-Ḥaḍramī | Short beginner list (popular in Somali teaching) |
| *Minhāj al-Ṭālibīn* | Imam al-Nawawī | Main relied-upon text (Kitāb al-Janāʾiz) |
| *al-Majmūʿ Sharḥ al-Muhadhdhab* | Imam al-Nawawī | Evidence and disagreement in detail |
| *Rawḍat al-Ṭālibīn* | Imam al-Nawawī | Detailed rulings |
| *al-Adhkār* | Imam al-Nawawī | Supplications (Kitāb Adhkār al-Janāʾiz) |
| *Tuḥfat al-Muḥtāj* | Ibn Ḥajar al-Haytamī | Relied-upon later commentary on Minhāj |
| *Nihāyat al-Muḥtāj* | Shams al-Dīn al-Ramlī | Relied-upon later commentary on Minhāj |
| *Mughnī al-Muḥtāj* | al-Khaṭīb al-Shirbīnī | Commentary on Minhāj |
| *Kifāyat al-Akhyār* | Taqī al-Dīn al-Ḥiṣnī | Commentary on Abū Shujāʿ |
| *ʿUmdat al-Sālik* | Ibn al-Naqīb al-Miṣrī | Concise manual |

> **Important:** Arabic quotations from these books were written from the researcher's knowledge of the standard texts and have **not yet been checked against a printed edition**. They must be verified word-for-word (see `rev_01`).
>
> When a step says "Minhāj" or "al-Majmūʿ", it means the Kitāb al-Janāʾiz chapter of that book. Exact page/volume citations depend on the edition and should be added by the reviewer.

---

## 6. Basis of the whole topic

**Matn Abī Shujāʿ** states that four things are owed to every deceased Muslim:

- **AR:** وَيَلْزَمُ فِي الْمَيِّتِ أَرْبَعَةُ أَشْيَاءَ: غُسْلُهُ، وَتَكْفِينُهُ، وَالصَّلَاةُ عَلَيْهِ، وَدَفْنُهُ.
- **SO:** Qofka muslimka ah ee dhinta waxaa waajib ah afar arrimood: in la maydho, in la kafanto, in lagu tukado (salaadda janaasada), iyo in la aaso.
- **EN:** Four things are obligatory regarding the deceased: washing him, shrouding him, praying over him, and burying him.

All four are **Fard Kifāyah** (communal obligations) in the Shafi'i school. (Exceptions — e.g. the battlefield martyr — are in `09_exceptions_and_differences.md`.)

---

## 7. Review process proposed

1. Scholar reads each section and marks each step ✅, edits it, or rejects it.
2. Scholar resolves every 🔴 item in `10_scholar_review_register.md` and writes the chosen position.
3. A native Somali speaker with religious vocabulary reviews all Somali text (the Somali in this draft is clear but should be checked for regional wording — Northern/Southern usage).
4. Qur'anic text replaced from a verified mushaf; hadith numbers added.
5. Scholar signs the approval sheet (name, ijazah/credentials, date). Only then does Phase 2 (design) begin.

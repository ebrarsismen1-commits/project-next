"""Render results.json as the Markdown tables used in SCORING_SIMULATIONS.md.

    python3 -I docs/challenge/simulations/make_tables.py
"""
import json
import os

R = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "results.json")))
SHORT = {"M0_raw_minutes": "M0 raw minutes", "M1u_pct_uncapped": "M1u % of par, uncapped",
         "M1_pgr_cap100": "M1 PGR cap 100 % (current)", "M1b_pgr_cap120": "M1b PGR cap 120 % (E3 arm)",
         "M1w_cap100_weekly_cap": "M1w cap 100 %, weekly cap",
         "M2_consistency": "M2 Consistency, w = planned days", "M2p_consistency_par": "M2p Consistency, days-par",
         "M3_hybrid": "M3 hybrid 0.7·M1 + 0.3·M2", "M3p_hybrid_par": "M3p hybrid 0.7·M1 + 0.3·M2p",
         "M4_cap100_tb_consistency": "M4 M1, tiebreak M2", "M4p_cap100_tb_consistency_par": "M4p M1, tiebreak M2p"}
ORDER = list(SHORT)
PERS = ["walker", "pilates", "runner", "strength", "weekend", "cyclist", "returner"]


def t_baseline(key):
    b = R[key]
    print("| Model | " + " | ".join(PERS) + " | spread | tie rate | top-effort wins |")
    print("|---|" + "---|" * (len(PERS) + 3))
    for m in ORDER:
        v = b[m]
        print(f"| {SHORT[m]} | " + " | ".join(f"{v['win_rate_by_persona'][p]:.3f}" for p in PERS)
              + f" | **{v['fairness_spread']:.3f}** | {v['tie_rate']:.3f} | {v['top_effort_win']:.3f} |")


def t_duration():
    print("| Model | D=7 spread / ties | D=14 spread / ties | D=28 spread / ties |")
    print("|---|---|---|---|")
    for m in ORDER:
        cells = [R[k][m] for k in ("R2_duration_D7", "R1_baseline_D14", "R2_duration_D28")]
        print(f"| {SHORT[m]} | " + " | ".join(f"{c['fairness_spread']:.3f} / {c['tie_rate']:.3f}" for c in cells) + " |")


def t_member0():
    keys = ["R3_control", "R3_sandbag_floor", "R3_sandbag_nofloor", "R4_effort_1.1", "R4_effort_1.5",
            "R5_sick_nopause", "R5_sick_pause", "R6_starter_par", "R8_late_join_3days", "R9_easy_threshold_0.2"]
    ms = [m for m in ORDER if m not in ("M0_raw_minutes",)]
    print("| Scenario (member 0) | " + " | ".join(SHORT[m].split(" ")[0] for m in ms) + " |")
    print("|---|" + "---|" * len(ms))
    for k in keys:
        print(f"| {k} | " + " | ".join(f"{R[k][m]['member0_win']:.3f}" for m in ms) + " |")


def t_sens():
    sel = ["M1_pgr_cap100", "M1b_pgr_cap120", "M2_consistency", "M2p_consistency_par", "M4p_cap100_tb_consistency_par"]
    print("| Setting | " + " | ".join(SHORT[m].split(" ")[0] + " spread / ties" for m in sel) + " |")
    print("|---|" + "---|" * len(sel))
    for k, v in R["R7_sensitivity"].items():
        if k.startswith(("floor_factor", "days_par_thr")):
            continue
        print(f"| {k} | " + " | ".join(f"{v[m]['fairness_spread']:.3f} / {v[m]['tie_rate']:.3f}" for m in sel) + " |")
    print()
    print("Sandbagger (member 0, 50 % pre-join dip) win rate by floor factor:")
    print()
    print("| floor_factor | M1 | M1b | M2p |")
    print("|---|---|---|---|")
    for k, v in R["R7_sensitivity"].items():
        if k.startswith("floor_factor"):
            print(f"| {k.split('=')[1]} | " + " | ".join(f"{v[m]['member0_win']:.3f}" for m in ("M1_pgr_cap100", "M1b_pgr_cap120", "M2p_consistency_par")) + " |")


def t_m2():
    print("| Scenario | spread | tie rate | member-0 win |")
    print("|---|---|---|---|")
    for k, v in R["R10_m2"].items():
        x = v["M1_pgr_cap100"]
        print(f"| {k} | {x['fairness_spread']:.3f} | {x['tie_rate']:.3f} | {x['member0_win']:.3f} |")
    print()
    x = R["R10_m2"]["baseline"]["M1_pgr_cap100"]["win_rate_by_persona"]
    print("Baseline win rate by persona (m = 2.0): " + ", ".join(f"{p} {x[p]:.3f}" for p in PERS))


for title, fn in [("T1 baseline D=14 (N=%d crews)" % R["meta"]["N_main"], lambda: t_baseline("R1_baseline_D14")),
                  ("T2 duration", t_duration), ("T3 adversarial / edge scenarios", t_member0),
                  ("T4 sensitivity", t_sens), ("T5 candidate m = 2.0", t_m2)]:
    print(f"\n#### {title}\n")
    fn()
print(f"\nDays-par sandbag check (thr 0.8, M2p member-0 win): {R['R7_sensitivity']['days_par_thr=0.8']['M2p_consistency_par']['member0_win']:.3f}")

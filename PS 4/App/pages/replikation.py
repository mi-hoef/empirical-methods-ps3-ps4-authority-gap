import streamlit as st

import pandas as pd
import pyfixest as pf
from pathlib import Path
import numpy as np
import plotly.graph_objects as go
from scipy.stats import norm

# Load data
data_path = Path(__file__).resolve().parents[1] / "data" / "df_Institutions_raw.csv"
df = pd.read_csv(data_path)

# Rename variables
df = df.rename(columns={
    "Response Num": "y_likert",
    "Response Expert Num": "expert_likert",
    "FemaleExpert": "female_expert"})

# Correct expert assignment
mask = (df["Question"] == "Q6") & (df["Expert"] == "Samuelson")

df.loc[mask, "female_expert"] = 1
df.loc[mask, "expert_likert"] = -1

# Calculate match and distance
df["match"] = (df["y_likert"] == df["expert_likert"]).astype(float)
df["distance"] = abs(df["y_likert"] - df["expert_likert"])

# Preserve missing values
df.loc[df[["y_likert", "expert_likert"]].isna().any(axis=1), "match"] = float("nan")


# Regression: Match
model_match = pf.feols(
    "match ~ female_expert | ID + Question",
    data=df,
    vcov={"CRV1": "ID"})

# Regression: Distance
model_distance = pf.feols(
    "distance ~ female_expert | ID + Question",
    data=df,
    vcov={"CRV1": "ID"})

# Create regression table
def format_estimate(model):
    coef = model.coef()["female_expert"]
    p = model.pvalue()["female_expert"]
    stars = "***" if p < 0.01 else "**" if p < 0.05 else "*" if p < 0.10 else ""
    return f"{coef:.3f}{stars}"

table2 = pd.DataFrame({
    "Match": [
        format_estimate(model_match),
        f"({model_match.se()['female_expert']:.3f})",
        str(model_match._N),
        "Yes",
        "Yes"],
    "Distance": [
        format_estimate(model_distance),
        f"({model_distance.se()['female_expert']:.3f})",
        str(model_distance._N),
        "Yes",
        "Yes"]}, index=[
    "Female expert",
    "",
    "Num. Obs.",
    "Respondent fixed effects",
    "Question fixed effects"])

# Interpretations for hover tooltips
match_interpretation = (
    "Respondents are on average  1.1 percentage points more likely "
    "to agree with female experts than with male experts, holding all other factors constant.")

distance_interpretation = (
    "The absolute distance between respondents' and "
    "experts' opinions is on average 0.025 points smaller for "
    "female experts than for male experts, holding all other factors constant.")

table2.loc["Female expert", "Match"] = (
    f'<span class="coef-tooltip">'
    f'{format_estimate(model_match)}'
    f'<span class="tooltip-text">{match_interpretation}</span>'
    f'</span>')

table2.loc["Female expert", "Distance"] = (
    f'<span class="coef-tooltip">'
    f'{format_estimate(model_distance)}'
    f'<span class="tooltip-text">{distance_interpretation}</span>'
    f'</span>')

# FIGURE 3 – Create subgroup variables
#########################################################################################

df_fig3 = df.copy()

# Gender
df_fig3["male"] = df_fig3["Gender"].map({
    "Male": 1,
    "Female": 0})

# Age
df_fig3["old"] = (df_fig3["Age"] == "65+ years old").astype(int)
df_fig3.loc[df_fig3["Age"].isna(), "old"] = np.nan

# Education
df_fig3["degree"] = df_fig3["Education"].isin([
    "Associates or technical degree",
    "Bachelor’s degree",
    "Graduate or professional degree (MA, MS, MBA, PhD, JD, MD, DDS etc.)"]).astype(int)

df_fig3.loc[
    df_fig3["Education"].isna() |
    (df_fig3["Education"] == "Prefer not to say"),
    "degree"] = np.nan

# Ethnicity
df_fig3["white"] = (df_fig3["Ethnicity"] == "White or Caucasian").astype(int)

df_fig3.loc[
    df_fig3["Ethnicity"].isna() |
    (df_fig3["Ethnicity"] == "Prefer not to say"),
    "white"] = np.nan

# Politics
df_fig3["republican"] = (df_fig3["Politics"] == "Republican").astype(int)

df_fig3.loc[
    df_fig3["Politics"].isna() |
    (df_fig3["Politics"] == "Prefer not to say"),
    "republican"] = np.nan

# Economic knowledge
df_fig3["econ"] = (
    df_fig3["Econknowl"].notna() &
    (df_fig3["Econknowl"] >= 6)).astype(int)

#########################################################################
# Regression with subgroups
# Function for subgroup regressions
def subgroup_regression(variable, labels):

    d = df_fig3.copy()
    d["interaction"] = d["female_expert"] * d[variable]

    model = pf.feols(
        "match ~ female_expert + interaction | ID + Question",
        data=d,
        vcov={"CRV1": "ID"})

    b = model.coef()
    V = model._vcov

    # Effects
    effect_0 = b["female_expert"]
    effect_1 = b["female_expert"] + b["interaction"]

    # Standard errors
    se_0 = np.sqrt(V[0, 0])
    se_1 = np.sqrt(V[0, 0] + V[1, 1] + 2 * V[0, 1])

    # P-value for group difference
    p = 2 * norm.sf(abs(b["interaction"] / np.sqrt(V[1, 1])))

    return pd.DataFrame({
        "Group": labels,
        "Effect": [effect_0, effect_1],
        "Lower": [effect_0 - 1.96 * se_0, effect_1 - 1.96 * se_1],
        "Upper": [effect_0 + 1.96 * se_0, effect_1 + 1.96 * se_1],
        "p": [p, np.nan]})

# Overall effect
overall_effect = model_match.coef()["female_expert"]
overall_se = model_match.se()["female_expert"]

overall = pd.DataFrame({
    "Group": ["All"],
    "Effect": [overall_effect],
    "Lower": [overall_effect - 1.96 * overall_se],
    "Upper": [overall_effect + 1.96 * overall_se],
    "p": [np.nan]})

# Combine all results
results = pd.concat([
    overall,
    subgroup_regression("male", ["Female", "Male"]),
    subgroup_regression("old", ["<65", "65+"]),
    subgroup_regression("degree", ["No degree", "Degree"]),
    subgroup_regression("white", ["Non-White", "White"]),
    subgroup_regression("republican", ["Non-Republican", "Republican"]),
    subgroup_regression("econ", ["Low", "High"])], ignore_index=True)

# FIGURE 3 – Create coefficient plot

fig3 = go.Figure()

fig3.add_trace(go.Scatter(
    x=results["Effect"],
    y=results["Group"],
    mode="markers+text",
    text=results["Effect"].map(lambda x: f"{x:.3f}"),
    textposition="top center",
    marker=dict(
        color="#263547",
        size=9),
    error_x=dict(
        type="data",
        symmetric=False,
        array=results["Upper"] - results["Effect"],
        arrayminus=results["Effect"] - results["Lower"],
        color="#263547",
        thickness=1.5,
        width=0)))

# Vertical zero line
fig3.add_vline(
    x=0,
    line_dash="dash",
    line_color="gray")

# Design
fig3.update_layout(
    template="plotly_white",
    font=dict(family="Georgia", size=14),
    height=650,
    xaxis_title="Coefficient on female expert",
    yaxis=dict(autorange="reversed"),
    xaxis=dict(
        range=[-0.065, 0.075],
        tickformat=".3f",
        showgrid=False
    ),
    showlegend=False)

# Save actual results
revealed_trace = go.Scatter(fig3.data[0])

# Initial state: all points at zero
hidden_trace = go.Scatter(
    x=np.zeros(len(results)),
    y=results["Group"],
    mode="markers",
    marker=dict(color="#263547", size=9),
    text=[""] * len(results),
    error_x=dict(visible=False),
    hoverinfo="skip")

# Define animation states
fig3.frames = [
    go.Frame(name="hidden", data=[hidden_trace]),
    go.Frame(name="revealed", data=[revealed_trace])]

# Set initial state
fig3.data[0].update(
    x=np.zeros(len(results)),
    mode="markers",
    text=[""] * len(results),
    error_x=dict(visible=False),
    hoverinfo="skip")

# Restore confidence intervals and hover after reveal
revealed_trace.error_x.visible = True
revealed_trace.hoverinfo = "all"

fig3.frames = [
    go.Frame(name="hidden", data=[hidden_trace]),
    go.Frame(name="revealed", data=[revealed_trace])]

# Animation buttons
fig3.update_layout(
    updatemenus=[dict(
        type="buttons",
        direction="right",
        x=0.5,
        xanchor="center",
        y=1.12,
        showactive=False,
        buttons=[
            dict(
                label="Reveal results",
                method="animate",
                args=[["revealed"], {
                    "frame": {"duration": 1000, "redraw": True},
                    "transition": {
                        "duration": 1000,
                        "easing": "cubic-in-out"
                    },
                    "mode": "immediate"}]),
            dict(
                label="Reset",
                method="animate",
                args=[["hidden"], {
                    "frame": {"duration": 800, "redraw": True},
                    "transition": {"duration": 800},
                    "mode": "immediate"}])])])
#####





# Replace the placeholder text for each result.
TABLE_2_TITLE = "Differential effect of seeing a female expert's opinion"
TABLE_2_DESCRIPTION = "The variable MATCH indicates whether the survey respondents and the experts shared the same opinion on a particular topic. The variable DISTANCE indicates how far apart their opinions are."
FIGURE_3_TITLE = "Coefficient for the MATCH variable by different subgroups"
FIGURE_3_DESCRIPTION = "The figure shows the results of a regression analysis using dummy variables for various socio-economic characteristics. Positive coefficients indicate a higher degree of agreement with female experts."

st.title("Result presentation")

for key, label, title, description in (
    ("table-2", "Table 1 · Replication of the main results", TABLE_2_TITLE, TABLE_2_DESCRIPTION),
    ("figure-3", "Figure 1 Replication of Figure 3", FIGURE_3_TITLE, FIGURE_3_DESCRIPTION),
):
    with st.container(key=f"result-panel-{key}"):
        st.html(f'<p class="section-label">{label}</p>')
        st.subheader(title)
        st.markdown(description)
        # Replace this line with the chart when it is ready.
        if key == "table-2":
            st.html("""
            <style>
            .regression-table {
                border-collapse: collapse;
                font-family: Georgia, serif;
                width: 100%;
                border-top: 2px solid currentColor;
                border-bottom: 2px solid currentColor;}

            .regression-table th,
            .regression-table td {
                border: none !important;
                padding: 10px 18px;
                text-align: center;
                font-weight: normal;
                background: transparent !important;}

            .regression-table tbody th {
                text-align: left;}

            .regression-table thead {
                border-bottom: 1px solid currentColor;}

            .regression-table tbody tr:nth-child(2) {
                border-bottom: 1px solid currentColor;}
            .coef-tooltip {
            position: relative;
            display: inline-block;
            cursor: help;
            border-bottom: 1px dotted currentColor;}

        .coef-tooltip .tooltip-text {
            visibility: hidden;
            opacity: 0;
            position: absolute;
            bottom: 140%;
            left: 50%;
            transform: translateX(-50%);
            width: 260px;
            background-color: #263547;
            color: white;
            padding: 12px;
            border-radius: 8px;
            font-family: Arial, sans-serif;
            font-size: 14px;
            line-height: 1.5;
            text-align: left;
            z-index: 1000;
            transition: opacity 0.2s;}

        .coef-tooltip:hover .tooltip-text {
            visibility: visible;
            opacity: 1;}
            </style>
            """ + table2.to_html(
                classes="regression-table",
                border=0,
                escape=False))
            st.caption("Standard errors clustered at the respondent level.")
        else:
            st.plotly_chart(fig3, use_container_width=True)


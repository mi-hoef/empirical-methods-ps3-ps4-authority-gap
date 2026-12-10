from html import escape
import re
from latex2mathml.converter import convert

import streamlit as st

# Replace the placeholder text for each card.
CARDS = (
    {
        "title": "1. Interpreting the Match and Distance Effects (Easy)",
        "question": r"""
In the survey, both experts and respondents rate each statement on a
5-point Likert scale ranging from -2 ("Strongly Disagree") to +2
("Strongly Agree").

Table 1 estimates the causal effect of seeing a female expert's opinion
relative to a male expert's identical opinion using a two-way fixed
effects OLS model:

$$Y_{iq} = \delta \cdot FemX_{iq} + \phi_q + u_i + \varepsilon_{iq}$$

where i indexes respondents and q indexes the 10 statements:

$FemX_{iq} \in \{0,1\}$: Binary indicator equal to 1 if respondent i
is shown a female expert on statement q, and 0 otherwise.

$u_i$: Respondent fixed effects.

$\phi_q$: Statement fixed effects.

$\varepsilon_{iq}$: Idiosyncratic error term.

$Y_{iq}$: Two outcomes:

1. Match Effect ($Match_{iq} \in \{0,1\}$):
Equal to 1 if the respondent chooses the exact same option on the
5-point Likert scale as the expert, and 0 otherwise.
Here, $\delta$ measures the change in the probability of an exact match.

2. Distance Effect ($Distance_{iq} \in \{0,1,2,3,4\}$):
The absolute difference between the respondent's and the expert's
Likert-scale answers (0 = exact agreement; 4 = maximum disagreement).
Here, $\delta$ measures the change in the absolute opinion gap.

Look at the Table 1 estimates (** indicates p < 0.05).
Assuming strict exogeneity and causal identification hold, how do
you interpret the signs and magnitudes of both causal effects?
Why do opposite signs point in the same direction?
""",
        "answer": r"""
Match effect ($\hat{\delta} = 0.011$, SE = 0.005):

On average, seeing a female expert increases the probability of
choosing the exact same Likert-scale answer by 1.1 percentage points,
compared to seeing a male expert expressing the identical view,
controlling for respondent and statement fixed effects.

Distance effect ($\hat{\delta} = -0.025$, SE = 0.011):

On average, seeing a female expert reduces the absolute opinion gap
between the respondent and the expert by 0.025 points on the 5-point
Likert scale, compared to seeing a male expert expressing the identical
view, controlling for respondent and statement fixed effects.

Why opposite signs agree:

A positive Match coefficient means more exact agreement, while a
negative Distance coefficient means respondents' opinions are closer
to the expert's view. Both therefore point to slightly stronger
persuasion by female experts.
""",
    },
    {
        "title": "2. Fixed Effects and Assumptions (Medium)",
        "question": r"""
Based on the two-way fixed effects model from Question 1, consistency
in a short panel depends on assumptions about unobserved heterogeneity
($u_i$) and the idiosyncratic error term ($\varepsilon_{iq}$).

(a) Why do the authors use respondent fixed effects ($u_i$) and
statement fixed effects ($\phi_q$) instead of estimating a simple
Pooled OLS model?

Which assumption about the unobserved individual effect $u_i$
does this relax, and what trade-off does this create regarding
the idiosyncratic error term $\varepsilon_{iq}$?

(b) Why does the within transformation or de-meaning require
Strict Exogeneity,

$$\operatorname{Cov}(FemX_{is}, \varepsilon_{iq}) = 0$$

$$\forall s,q \in \{1,\ldots,10\}$$

rather than Contemporaneous Exogeneity?

How could the fixed order of the 10 statements threaten this assumption?
""",
        "answer": r"""
(a) Pooled OLS keeps $u_i$ in the error term and requires
Uncorrelated Effects:

$$\operatorname{Cov}(FemX_{iq},u_i)=0$$

Fixed Effects eliminates $u_i$ and $\phi_q$ through two-way
de-meaning, allowing for Arbitrary Effects, meaning that
$FemX_{iq}$ may be correlated with $u_i$.

Trade-off:

In the standard short-panel Fixed Effects framework, relaxing
the assumption on $u_i$ comes with a stronger exogeneity
requirement concerning $\varepsilon_{iq}$.

(b) Respondent-level de-meaning subtracts each respondent's
mean across all statements:

$$FemX_{iq}-\overline{FemX}_i$$

$$\varepsilon_{iq}-\bar{\varepsilon}_i$$

The conventional Strict Exogeneity assumption therefore requires
the treatment to be uncorrelated with the error term across all
statements, not just within the same statement.

Because all respondents see the statements in the same fixed order,
spillover effects from earlier questions may affect attention or
response behaviour in later questions.

This can create correlation across statements ($s\neq q$),
potentially violating Strict Exogeneity.
""",
    },
    {
        "title": "3. Correlated Unobservables and Omitted Variable Bias (Hard)",
        "question": r"""
As usual, we worry about bias in OLS results from correlated
unobservables.

In the experiment, respondents see each expert's name, title,
photo, and university affiliation.

Suppose that female experts happen to have fewer national newspaper
appearances and lower academic citation counts on average than
male professors, including after accounting for the fixed effects.

Using the omitted variable bias framework, what kind of bias
(positive or negative) would you expect on both the Match estimate

$$\hat{\delta}_{Match}=0.011$$

and the Distance estimate

$$\hat{\delta}_{Distance}=-0.025$$

assuming that media visibility and academic prestige increase
persuasiveness?

What would this imply for the true causal effects and the
authors' main conclusion?
""",
        "answer": r"""
Unobserved expert traits $z_{iq}$, such as media visibility or
academic prestige, are omitted from the regression and may remain
correlated with $FemX_{iq}$ after accounting for fixed effects.

Applying the OVB formula yields:

$$\operatorname{plim}\hat{\delta}=\delta+\gamma\beta_z$$

where

$$\beta_z=\frac{\operatorname{Cov}(\widetilde{FemX},\tilde{z})}
{\operatorname{Var}(\widetilde{FemX})}$$

The tildes indicate variables residualised with respect to the
respondent and statement fixed effects.

$\gamma$ is the effect of the omitted trait on the respective
outcome, and $\beta_z$ captures its association with seeing
a female expert.

Under the assumed negative association between expert gender
and prestige:

$$\beta_z<0$$

Match:

Higher prestige increases exact agreement ($\gamma>0$).

$$ (+)\times(-)=(-) $$

This implies a negative (downward) bias.
The estimated coefficient of 0.011 understates the true
positive effect.

Distance:

Higher prestige reduces the absolute opinion gap ($\gamma<0$).

$$ (-)\times(-)=(+) $$

This implies a positive (upward) bias.
The estimated coefficient of -0.025 understates the magnitude
of the true negative effect.

Conclusion:

Under these assumptions, both estimates are biased towards zero.
The true persuasion effects would be larger in magnitude,
reinforcing the authors' conclusion that female economists
do not face an authority gap.
""",},)

def render_math(text):
    parts = re.split(r"(\$\$.*?\$\$|\$.*?\$)", text, flags=re.DOTALL)
    result = []

    for part in parts:
        if part.startswith("$$") and part.endswith("$$"):
            formula = convert(part[2:-2], display="block")
            result.append(formula)

        elif part.startswith("$") and part.endswith("$"):
            formula = convert(part[1:-1])
            result.append(formula)

        else:
            result.append(escape(part).replace("\n", "<br>"))

    return "".join(result)

def turn_card(state_key: str) -> None:
    st.session_state[state_key] = not st.session_state.get(state_key, False)


st.title("Exam questions")

with st.container(key="exam-layout"):
    for index, (column, card) in enumerate(zip(st.columns(len(CARDS)), CARDS), start=1):
        state_key = f"exam-card-{index}-answer"
        show_answer = st.session_state.get(state_key, False)
        face = "answer" if show_answer else "question"

        with column, st.container(key=f"study-card-{index}"):
            # Both faces share one grid cell so even a longer answer cannot resize the card.
            st.markdown(f"### {card['title']}")
            st.markdown(card[face])
            st.button(
                f"Show {'question' if show_answer else 'answer'}",
                key=f"turn-exam-card-{index}",
                on_click=turn_card,
                args=(state_key,),
                type="primary",
            )

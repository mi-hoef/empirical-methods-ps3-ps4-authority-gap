import streamlit as st

PAPER_SUMMARY = (
    "Economics experts carry strong authority in the media, yet women remain underrepresented despite equal "
    "qualifications. While earlier research shows a “supply-side” gender gap such as senior women being less "
    "willing or confident in sharing views publicly, Sievertsen and Smith (2025) flip the question to the "
    "“demand side” of the market for economics expertise: Are female economics professors perceived as less "
    "persuasive than their male colleagues when expressing the exact same professional opinions in political "
    "and public debates? Specifically, this paper examines how experts’ gender affects their persuasiveness "
    "when their academic credentials, such as professor title and university affiliation, are visible and "
    "when they are not.\n\n"
    "We replicated the main results using the raw data of the primary survey experiment, where around "
    "3,000 participants evaluated 10 current policy statements on topics such as AI’s economic impact and "
    "a junk food advertising ban. At the same time, the survey participants were randomly shown the identical "
    "opinion of either a female or a male economics professor from an elite US university with their credentials, "
    "creating roughly 30,000 observations. Because the expressed opinion is held identical and only expert’s "
    "gender varies, any difference in public agreement isolates the effect of expert gender. To measure this "
    "effect, we use an OLS regression with respondent and statement fixed effects, which accounts for baseline "
    "differences across those respondents and statements.\n\n"
    "Surprisingly, the main results challenge the idea of a general authority gap. When academic credentials "
    "are visible, the survey participants are 1.1 percentage points more likely to share the exact same opinion "
    "as a female expert than as a male expert expressing the same view (“Match effect”), and their answers move "
    "0.025 points closer on a 5-point agreement scale to those of female experts. This pattern holds broadly "
    "across participant groups – with stronger positive effects among younger and non-Republican participants, "
    "and no significant penalty in any subgroup.\n\n"
    "Female economics experts are at least as persuasive as their male peers when credentials are visible – "
    "possibly because women are seen as more trustworthy. Their visible professor title and university affiliation "
    "act as a strong credibility and seniority signal that might overcome stereotypes. Moreover, the authors "
    "rule out that the survey participants favored their own gender or guessed the study’s purpose. However, "
    "since the sample is slightly younger and more educated than the average US population and only 7 of 43 "
    "economics professors are women (taken from the US Economic Experts Panel), these findings in economics "
    "should be generalized with caution."
)

st.title("Paper summary")
st.html(
    """
    <section class="research-question">
        <p class="section-label">Research question</p>
        <h2>Do female experts face an authority gap in economics?</h2>
    </section>
    """
)

with st.container(key="summary-layout"):
    summary, reference = st.columns([2, 1], gap="large")
    with summary:
        st.markdown(PAPER_SUMMARY)
    with reference:
        with st.container(key="paper-reference"):
            st.html('<p class="section-label">Paper reference</p>')
            st.markdown("**Do Female Experts Face an Authority Gap? Evidence from Economics**")
            st.markdown("Sievertsen & Smith (2025)")

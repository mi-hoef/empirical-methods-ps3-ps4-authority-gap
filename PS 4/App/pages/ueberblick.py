import streamlit as st

# Replace the placeholder text with the summary text.
EXPERIMENTAL_DESIGN = "Placeholder for experimental design text"
MAIN_FINDING = "Placeholder for main finding text"
INTERPRETATION = "Placeholder for interpretation text"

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
        for heading, text in (
            ("Experimental design", EXPERIMENTAL_DESIGN),
            ("Main finding", MAIN_FINDING),
            ("Interpretation", INTERPRETATION),
        ):
            st.subheader(heading)
            st.markdown(text)
    with reference:
        with st.container(key="paper-reference"):
            st.html('<p class="section-label">Paper reference</p>')
            st.markdown("**Do Female Experts Face an Authority Gap? Evidence from Economics**")
            st.markdown("Sievertsen & Smith (2025)")

import streamlit as st

# Replace the placeholder text for each result.
TABLE_2_TITLE = "Placeholder for Table 2 title"
TABLE_2_DESCRIPTION = "Placeholder for Table 2 description"
FIGURE_3_TITLE = "Placeholder for Figure 3 title"
FIGURE_3_DESCRIPTION = "Placeholder for Figure 3 description"

st.title("Result presentation")

for key, label, title, description in (
    ("table-2", "Table 2 · Columns 1 and 3", TABLE_2_TITLE, TABLE_2_DESCRIPTION),
    ("figure-3", "Figure 3", FIGURE_3_TITLE, FIGURE_3_DESCRIPTION),
):
    with st.container(key=f"result-panel-{key}"):
        st.html(f'<p class="section-label">{label}</p>')
        st.subheader(title)
        st.markdown(description)
        # Replace this line with the chart when it is ready.
        st.markdown("Placeholder for chart")

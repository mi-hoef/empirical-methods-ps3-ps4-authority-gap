from html import escape
from pathlib import Path

import streamlit as st

st.set_page_config(page_title="Authority Gap", page_icon="📈", layout="wide")
st.html(Path(__file__).with_name("design.css"))

pages = [
    st.Page("pages/ueberblick.py", title="Paper summary", default=True),
    st.Page(
        "pages/replikation.py",
        title="Result presentation",
        url_path="result-presentation",
    ),
    st.Page(
        "pages/erweiterung.py",
        title="Exam questions",
        url_path="exam-questions",
    ),
]
page = st.navigation(pages, position="hidden")
base_url = st.get_option("server.baseUrlPath").strip("/")
home_url = f"/{base_url}/" if base_url else "/"

links = []
for item in pages:
    current = ' aria-current="page"' if item.url_path == page.url_path else ""
    href = escape(f"{home_url}{item.url_path}", quote=True)
    links.append(f'<a href="{href}"{current}>{escape(item.title)}</a>')

st.html(
    f"""
    <header class="site-header">
        <a class="site-brand" href="{escape(home_url, quote=True)}">
            <span class="site-brand-icon" aria-hidden="true">📈</span> Authority Gap
        </a>
        <nav class="site-nav" aria-label="Main navigation">{''.join(links)}</nav>
    </header>
    """
)
page.run()
st.html(
    '<footer class="site-footer">'
    '<strong>The Fixed Effects</strong> · Empirical Methods · University of Zurich · PS 4'
    '</footer>'
)

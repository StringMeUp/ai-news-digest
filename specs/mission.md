# Mission

**AI News** collects AI articles from RSS feeds, shows them as cards, and lets me filter, search and bookmark them. It is for developers who want one short page a day instead of ten open tabs. It is the course project for IT 502, built in small phases with spec-driven development.

## Features

- **Articles:** a card grid, newest first, with title, summary, source, tag, date and a bookmark button. A card says whether its summary was written by AI or comes from the feed.
- **Filters:** one tag, only bookmarked, a text search in title and summary, and "Load more".
- **Digest:** "Today's top 5" above the grid. These are the newest articles of the last 24 hours, at most 2 per source.
- **Sources:** list, add, edit and delete feeds.
- **Collection:** n8n reads the source list from the backend every 3 hours, reads each feed, and saves new articles. An AI step can shorten the text to two sentences and pick a better tag.
- **Daily message:** every morning n8n sends the digest to one Telegram chat.
- **MCP server:** an AI assistant such as Claude Code can search articles and get today's digest.

## Principles

1. The backend owns the rules. n8n only does timing, fetching and the optional AI call.
2. No duplicates: the database refuses a second article with the same URL.
3. AI is optional. If the AI call fails or no key is set, the feed's own text stays.
4. Reading is open. Every change needs the ingest key or the app password.

## Out of scope

User accounts, article full text, comments, email, personal recommendations.

## Success looks like

- The live page shows today's news without anyone starting the collection by hand.
- Running the collection twice adds no duplicates, and one broken feed doesn't stop the others.
- A bookmark is still there after a reload. A visitor without the password can't change anything.

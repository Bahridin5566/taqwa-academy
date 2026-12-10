#!/usr/bin/env python3
"""Publish topic_faith_quran_strengthens from inbox TXT."""

from convert_inbox_topics_batch import INBOX, faith_quran_strengthens_specs
from topic_inbox_converter import TopicConfig, publish_topic

if __name__ == "__main__":
    publish_topic(
        TopicConfig(
            topic_id="topic_faith_quran_strengthens",
            content_file="faith_quran_strengthens",
            block_prefix="faith_quran_strengthens",
            source_path=INBOX / "Как Коран укрепляет веру.txt",
            specs=faith_quran_strengthens_specs(),
            sources=[
                {
                    "type": "quran",
                    "title": "Qur'an",
                    "reference": "Yunus 10:57; Al-Isra 17:9; Al-Anfal 8:2",
                    "verificationStatus": "pending",
                },
                {
                    "type": "hadith",
                    "title": "Sahih al-Bukhari; Sahih Muslim; Musnad Ahmad",
                    "reference": "Muslim 804; Al-Bukhari 5027; Ahmad 23482",
                    "verificationStatus": "pending",
                },
                {
                    "type": "commentary",
                    "title": "Ibn al-Qayyim; An-Nawawi",
                    "reference": "Sources are stated alongside the relevant passages",
                    "verificationStatus": "pending",
                },
            ],
        )
    )

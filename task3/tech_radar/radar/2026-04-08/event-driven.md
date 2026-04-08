---
title: "Event-Driven Architecture"
ring: trial
quadrant: methods-and-patterns
tags: [integration, architecture, new]
---

Домены общаются через события вместо правок в DWH. Финтех кидает транзакции, клиника — операционные события, платформа подхватывает. Реализуется через Kafka + CDC.

P1 (монолит DWH), P6 (ESB).

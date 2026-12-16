"""Расчёт сводки для небольшого списка значений."""


def summarize(values: list[float]) -> dict[str, float]:
    if not values:
        return {"count": 0.0, "mean": 0.0}
    return {"count": float(len(values)), "mean": sum(values) / len(values)}

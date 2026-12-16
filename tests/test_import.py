import course_project
from course_project.summary import summarize


def test_package_import_and_summarize() -> None:
    assert course_project.__doc__ is not None
    assert summarize([]) == {"count": 0.0, "mean": 0.0}
    assert summarize([2.0, 4.0]) == {"count": 2.0, "mean": 3.0}
# How much should a grocery store reorder each week?

A reorder and vendor analysis in SQL and Python, using a year of real grocery purchases.

![Forecast error by rule](images/forecast_error.png)

## What I found

- **Don't order from last week's sales.** Using the average of the last 8 weeks cuts forecast error from 17.5% to 13.9%, which is 21% smaller.
- **The fancier safety-stock formula did not clearly win.** At equal cost, a flat buffer and a custom buffer per category both missed 1.1% of sales. The flat one ran short less often (8.1% of weeks against 10.0%), but did worse in its worst category (27% against 19%). I recommend the flat buffer, plus extra stock for the few categories that keep running short.
- **Start vendor talks with soft drinks.** Two vendors hold 33% each, so each has a reason to compete. In five other categories, such as laundry detergent, one vendor has more than half of sales and there is little room to push.

## How I tested it

I chose the forecast rule and the size of the flat buffer on weeks 14-26, then tested on weeks 27-52. Every forecast uses only past weeks.

## Files

| File | What it is |
|---|---|
| `reorder_analysis.ipynb` | The full analysis, with results shown |
| `sql/queries.sql` | The SQL queries (window functions, CTEs, ranking) |
| `prepare_data.py` | Turns 1.46 million raw purchases into the small files in `data/` |
| `data/` | Weekly sales and vendor sales for the 40 biggest categories |

## Run it

```bash
pip install -r requirements.txt
jupyter notebook reorder_analysis.ipynb
```

## Limits

- The data covers 2,469 households who shop often, not all store sales. The method carries over, but the dollar amounts do not.
- There is no data on stock levels, vendor costs or delivery times. I assume one order a week, arriving before the next week starts.
- Planned promotions are not in the forecast. That is the next step I would try.

**Data:** [Complete Journey](https://github.com/bradleyboehmke/completejourney) study by 84.51°, public domain (CC0), 2017.

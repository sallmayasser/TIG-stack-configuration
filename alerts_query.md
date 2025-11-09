# Alerts Query 

## 1- Server health query

```bash
data = from(bucket: "vm_metrics")
|> range(start: -1m)
|> filter(fn: (r) =>
    r["_measurement"] == "system" and
    r["_field"] == "uptime" and
    r["host"] == "device2")
|> aggregateWindow(every: 1m, fn: last, createEmpty: false)
|> difference()
|> map(fn: (r) => ({
    _time: r._time,
    _value: if r._value < 0.0 then 2.0 else 1.0
    ,host: r.host,              
}))
|> yield(name: "server_status")

```

## 2- Services Query 

```bash 
from(bucket: "vm_metrics")
  |> range(start: -1m)
  |> filter(fn: (r) => r["_measurement"] == "service_port_monitor")
  |> filter(fn: (r) => r["_field"] == "status")
  |> filter(fn: (r) => r["host"] == "device2")
  |> filter(fn: (r) => r["metric"] == "service")
  |> filter(fn: (r) => 
      r["service_name"] == "redis" or
      r["service_name"] == "nginx" or
      r["service_name"] == "mysqld"
  )
  |> aggregateWindow(every: 1m, fn: last, createEmpty: false)
  |> filter(fn: (r) => r["_value"] != 1)  // Trigger alert if service is down
  |> keep(columns: ["_time", "_value", "service_name", "host"])

```

## 3- Ports Query 
```bash
from(bucket: "vm_metrics")
  |> range(start: -1m)
  |> filter(fn: (r) => r["_measurement"] == "service_port_monitor")
  |> filter(fn: (r) => r["_field"] == "status")
  |> filter(fn: (r) => r["host"] == "device2")
  |> filter(fn: (r) => r["metric"] == "port")
  |> filter(fn: (r) => r["port"] == "80" or r["port"] == "6379" or r["port"] == "3306")
  |> aggregateWindow(every: 1m, fn: last, createEmpty: false)
  |> filter(fn: (r) => r["_value"] == 0)        // Only trigger if port is down (status == 0)
  |> keep(columns: ["_time", "_value", "port", "host"])

```

## 4- Files Existance Query 

```bash 
from(bucket: "vm_metrics")
  |> range(start: -24h)
  |> filter(fn: (r) => r["_measurement"] == "file_check")
  |> filter(fn: (r) => r["_field"] == "status")
  |> filter(fn: (r) => r["host"] == "device2")
  |> filter(fn: (r) =>
      r["file_name"] == "SR_2024204_USG" or
      r["file_name"] == "Competitors_Market_Share_per_subregion" or
      r["file_name"] == "Etisalat_Samples_Diff_Per_SubRegion_Android" or
      r["file_name"] == "Etisalat_Samples_Diff_Per_SubRegion_IOS" or
      r["file_name"] == "Network-202473-Cash_Regional" or
      r["file_name"] == "SR_2024170_Regional_base" or
      r["file_name"] == "SR_2023113_FLX" or
      r["file_name"] == "SR_2023113_BC" or
      r["file_name"] == "Orange_Samples_Diff_Per_SubRegion_IOS" or
      r["file_name"] == "Orange_Samples_Diff_Per_SubRegion_Android" or
      r["file_name"] == "SR_202475" or
      r["file_name"] == "SR_81845_MI_DAILY_TRAFFIC" or
      r["file_name"] == "SR_NW_2024114" or
      r["file_name"] == "SR_NW_2024112_MI_MTD" or
      r["file_name"] == "SR_NW_202470_4G_TRADE_ADDITION" or
      r["file_name"] == "Telecom_Samples_Diff_Per_SubRegion_Android" or
      r["file_name"] == "Telecom_Samples_Diff_Per_SubRegion_IOS" or
      r["file_name"] == "SR_202474_REGIONAL_RED"
  )
  |> aggregateWindow(every: 24h, fn: last, createEmpty: false)
  |> filter(fn: (r) => r["_value"] == 0)
  |> keep(columns: ["_time", "host", "file_name", "_value"])

```
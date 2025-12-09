#!/bin/bash

echo "================================================"
echo "DETAILED ANALYSIS FOR REPORT"
echo "================================================"
echo ""

echo "=== ROUND ROBIN ==="
echo "Backend Distribution:"
awk -F',' 'NR>1 {count[$3]++; total++} END {
    for(b in count) {
        printf "Backend %s: %d requests (%.1f%%)\n", b, count[b], count[b]*100/total
    }
    printf "Total: %d requests\n", total
}' results_lb/exp1_rr_c8_metrics.log | sort

echo ""
echo "Response Time Statistics:"
awk -F',' 'NR>1 {
    rt[NR]=$4; sum+=$4; count++
} END {
    asort(rt)
    mean = sum/count
    median = (count%2==0) ? (rt[count/2]+rt[count/2+1])/2 : rt[int(count/2)+1]
    p95_idx = int(count*0.95)
    p99_idx = int(count*0.99)
    printf "Mean: %.2f ms\n", mean
    printf "Median: %.2f ms\n", median  
    printf "P95: %.2f ms\n", rt[p95_idx]
    printf "P99: %.2f ms\n", rt[p99_idx]
}' results_lb/exp1_rr_c8_metrics.log

echo ""
echo "=== LEAST RESPONSE TIME ==="
echo "Backend Distribution:"
awk -F',' 'NR>1 {count[$3]++; total++} END {
    for(b in count) {
        printf "Backend %s: %d requests (%.1f%%)\n", b, count[b], count[b]*100/total
    }
    printf "Total: %d requests\n", total
}' results_lb/exp1_lrt_c8_metrics.log | sort

echo ""
echo "Response Time Statistics:"
awk -F',' 'NR>1 {
    rt[NR]=$4; sum+=$4; count++
} END {
    asort(rt)
    mean = sum/count
    median = (count%2==0) ? (rt[count/2]+rt[count/2+1])/2 : rt[int(count/2)+1]
    p95_idx = int(count*0.95)
    p99_idx = int(count*0.99)
    printf "Mean: %.2f ms\n", mean
    printf "Median: %.2f ms\n", median
    printf "P95: %.2f ms\n", rt[p95_idx]
    printf "P99: %.2f ms\n", rt[p99_idx]
}' results_lb/exp1_lrt_c8_metrics.log

echo ""
echo "=== HEALTH CHECK ANALYSIS ==="
awk -F',' 'NR>1 {
    total[$2]++
    if($6=="OK") {
        success[$2]++
        rtt_sum[$2]+=$5
        if($5 > max_rtt[$2]) max_rtt[$2]=$5
    }
} END {
    for(b in total) {
        succ = success[b]
        rate = int(succ * 100 / total[b])
        avg_rtt = rtt_sum[b] / success[b]
        printf "Backend %s: %d/%d success (%d%%), Avg RTT: %.2f ms, Max RTT: %.2f ms\n", 
               b, succ, total[b], rate, avg_rtt, max_rtt[b]
    }
}' results_lb/exp1_rr_c8_health.log | sort

echo ""
echo "================================================"
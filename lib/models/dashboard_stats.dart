class DashboardStats {
  final Map<String, dynamic> dealsStats;
  final Map<String, dynamic> recentActivities;
  final List<dynamic> upcomingTasks;
  final List<dynamic> attentionDeals;

  DashboardStats({
    required this.dealsStats,
    required this.recentActivities,
    required this.upcomingTasks,
    required this.attentionDeals,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    return DashboardStats(
      dealsStats: json['deals_stats'] ?? {},
      recentActivities: json['recent_activities'] ?? {},
      upcomingTasks: json['upcoming_tasks'] ?? [],
      attentionDeals: json['attention_deals'] ?? [],
    );
  }

  double get winRate => (dealsStats['win_rate'] as num?)?.toDouble() ?? 0.0;
  double get totalValue => (dealsStats['total_value'] as num?)?.toDouble() ?? 0.0;
  double get wonValue => (dealsStats['won_value'] as num?)?.toDouble() ?? 0.0;
  int get openDeals => (dealsStats['open_deals'] as num?)?.toInt() ?? 0;
  int get newClients => (recentActivities['new_clients'] as num?)?.toInt() ?? 0;
  int get completedTasks => (recentActivities['completed_tasks'] as num?)?.toInt() ?? 0;
  int get newDeals => (recentActivities['new_deals'] as num?)?.toInt() ?? 0;
}
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:logger/logger.dart';
import 'package:routemaster/classes/announcements_class.dart';
import 'package:routemaster/classes/schedule_class.dart';
import 'package:routemaster/screens/buy_ticket_screen.dart';
import 'package:routemaster/services/announcement_service.dart';
import 'package:routemaster/services/schedule_service.dart';
import 'package:loading_indicator/loading_indicator.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final ScheduleService _scheduleService = ScheduleService();
  final AnnouncementService _announcementService = AnnouncementService();
  final ScrollController _scrollController = ScrollController();
  final _logger = Logger();

  List<String> _fromAreas = [];
  List<String> _toAreas = [];
  List<String> _days = [];
  List<Schedule> _schedules = [];
  List<Announcement> _announcements = [];

  String? _selectedFromArea;
  String? _selectedToArea;
  String? _selectedDay;

  final bool _loading = false;
  bool _isLoadingFilters = true;
  bool _isLoadingAnnouncements = true;
  bool _isFetchingSchedules = false;
  bool _isAnnouncementsExpanded = false;
  bool _isSchedulesExpanded = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeFilters();
    _fetchAnnouncements();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeFilters() async {
    try {
      List<String> fromAreas = await _scheduleService.getUniqueFromAreas();
      List<String> toAreas = await _scheduleService.getUniqueToAreas();
      List<String> days = await _scheduleService.getUniqueDays();

      setState(() {
        _fromAreas = fromAreas;
        _toAreas = toAreas;
        _days = days;
        _isLoadingFilters = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading filters: $e';
        _isLoadingFilters = false;
      });
    }
  }

  Future<void> _fetchAnnouncements() async {
    List<Announcement> announcements =
        await _announcementService.getAnnouncements();
    setState(() {
      _announcements = announcements;
      _isLoadingAnnouncements = false;
    });
  }

  void _handleScroll() {
    if (_scrollController.position.userScrollDirection ==
        ScrollDirection.reverse) {
      setState(() {
        _isAnnouncementsExpanded = false;
        _isSchedulesExpanded = false;
      });
    }
  }

  void _toggleAnnouncements() {
    setState(() {
      _isAnnouncementsExpanded = !_isAnnouncementsExpanded;
      if (_isAnnouncementsExpanded) _isSchedulesExpanded = false;
    });
  }

  void _toggleSchedules() {
    setState(() {
      _isSchedulesExpanded = !_isSchedulesExpanded;
      if (_isSchedulesExpanded) _isAnnouncementsExpanded = false;
    });
  }

  Future<void> _fetchSchedules() async {
    if (_selectedFromArea == null ||
        _selectedToArea == null ||
        _selectedDay == null) {
      setState(() {
        _errorMessage = 'Please select all criteria';
      });
      return;
    }

    setState(() {
      _isFetchingSchedules = true;
      _errorMessage = null;
    });

    try {
      List<Schedule> schedules = await _scheduleService.getSchedules(
        _selectedFromArea!,
        _selectedToArea!,
        _selectedDay!,
      );

      setState(() {
        _schedules = schedules;
        _errorMessage = schedules.isEmpty
            ? 'No schedules found for the selected criteria.'
            : null;
      });
    } catch (e) {
      _logger.e('Error fetching schedules: $e');
      setState(() {
        _errorMessage = 'Error fetching schedules: $e';
      });
    } finally {
      setState(() {
        _isFetchingSchedules = false;
      });
    }
  }

  void _navigateToBuyTicketPage(Schedule schedule) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BuyTicketPage(
          scheduleID: schedule.scheduleID,
          fromLocation: schedule.fromArea,
          toLocation: schedule.toArea,
          day: schedule.day,
          time: schedule.times.join(', '),
          price: schedule.price,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: _loading
          ? Center(
              child: Container(
                width: double.infinity,
                height: 150,
                padding: const EdgeInsets.all(16),
                child: const LoadingIndicator(
                  indicatorType: Indicator.ballScale,
                  colors: [Colors.blue],
                  strokeWidth: 2,
                ),
              ),
            )
          : SingleChildScrollView(
              controller: _scrollController,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Dashboard',
                      style: TextStyle(fontSize: 25),
                      textAlign: TextAlign.left,
                    ),
                    const SizedBox(
                      height: 20,
                    ),
                    // Announcements Block
                    GestureDetector(
                      onTap: _toggleAnnouncements,
                      child: AnimatedContainer(
                        height: _isAnnouncementsExpanded ? 350 : 200,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          image: const DecorationImage(
                            image: AssetImage('assets/bus.jpeg'),
                            fit: BoxFit.fill,
                          ),
                          // color: Colors.blueAccent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Announcements',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(
                                  _isAnnouncementsExpanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                            if (_isAnnouncementsExpanded)
                              _isLoadingAnnouncements
                                  ? Container(
                                      width: double.infinity,
                                      height: 150,
                                      padding: const EdgeInsets.all(16),
                                      child: const LoadingIndicator(
                                        indicatorType: Indicator.ballScale,
                                        colors: [Colors.blue],
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Expanded(
                                      child: SingleChildScrollView(
                                        scrollDirection: Axis.vertical,
                                        child: ListView.builder(
                                          shrinkWrap: true,
                                          physics:
                                              const NeverScrollableScrollPhysics(),
                                          itemCount: _announcements.length,
                                          itemBuilder: (context, index) {
                                            final announcement =
                                                _announcements[index];
                                            return Padding(
                                              padding:
                                                  const EdgeInsets.all(8.0),
                                              child: Container(
                                                decoration: BoxDecoration(
                                                  color: Colors.transparent
                                                      .withOpacity(0.8),
                                                  borderRadius:
                                                      BorderRadius.circular(25),
                                                  border: Border.all(
                                                      style: BorderStyle.solid,
                                                      color: Colors.white),
                                                ),
                                                child: ListTile(
                                                  title: Text(
                                                    announcement
                                                        .announcementText,
                                                    style: const TextStyle(
                                                        color: Colors.white),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                  subtitle: Text(
                                                    announcement
                                                        .announcementDateTime
                                                        .toString(),
                                                    style: const TextStyle(
                                                        color: Colors.white70),
                                                  ),
                                                  onTap: () {
                                                    showDialog(
                                                      context: context,
                                                      builder: (BuildContext
                                                          context) {
                                                        return AlertDialog(
                                                          title: const Text(
                                                              'Announcement Details'),
                                                          content: Text(announcement
                                                              .announcementText),
                                                          actions: [
                                                            TextButton(
                                                              onPressed: () {
                                                                Navigator.of(
                                                                        context)
                                                                    .pop();
                                                              },
                                                              child: const Text(
                                                                  'Close'),
                                                            ),
                                                          ],
                                                        );
                                                      },
                                                    );
                                                  },
                                                ),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 30,
                    ),
                    // Schedule Block
                    GestureDetector(
                      onTap: _toggleSchedules,
                      child: AnimatedContainer(
                        height: _isSchedulesExpanded ? 350 : 200,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeInOut,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          // color: Colors.green,
                          image: const DecorationImage(
                            image: AssetImage('assets/schedule.jpeg'),
                            fit: BoxFit.fill,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Schedules',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Icon(
                                  _isSchedulesExpanded
                                      ? Icons.expand_less
                                      : Icons.expand_more,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                            if (_isSchedulesExpanded)
                              _isLoadingFilters
                                  ? Container(
                                      width: double.infinity,
                                      height: 150,
                                      padding: const EdgeInsets.all(16),
                                      child: const LoadingIndicator(
                                        indicatorType: Indicator.ballScale,
                                        colors: [Colors.blue],
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : Expanded(
                                      child: SingleChildScrollView(
                                        child: Column(
                                          children: [
                                            // From Area Dropdown
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                color: Colors.transparent
                                                    .withOpacity(0.8),
                                                border: Border.all(
                                                    color: Colors.white),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: DropdownButton<String>(
                                                underline: Container(),
                                                isExpanded: true,
                                                hint: Text(
                                                  _selectedFromArea ??
                                                      'Select From Area',
                                                  style: const TextStyle(
                                                      color: Colors.white),
                                                ),
                                                items: _fromAreas
                                                    .map((String area) {
                                                  return DropdownMenuItem(
                                                    value: area,
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.white,
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                        border: Border.all(
                                                            color: Colors.grey),
                                                      ),
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 16,
                                                          vertical: 8),
                                                      child: Text(area),
                                                    ),
                                                  );
                                                }).toList(),
                                                onChanged: (newValue) {
                                                  setState(() {
                                                    _selectedFromArea =
                                                        newValue;
                                                  });
                                                },
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            // To Area Dropdown
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                color: Colors.transparent
                                                    .withOpacity(0.8),
                                                border: Border.all(
                                                    color: Colors.white),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: DropdownButton<String>(
                                                underline: Container(),
                                                isExpanded: true,
                                                hint: Text(
                                                  _selectedToArea ??
                                                      'Select To Area',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                items:
                                                    _toAreas.map((String area) {
                                                  return DropdownMenuItem(
                                                      value: area,
                                                      child: Text(area));
                                                }).toList(),
                                                onChanged: (newValue) {
                                                  setState(() {
                                                    _selectedToArea = newValue;
                                                  });
                                                },
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            // Day Dropdown
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 8),
                                              decoration: BoxDecoration(
                                                color: Colors.transparent
                                                    .withOpacity(0.8),
                                                border: Border.all(
                                                    color: Colors.white),
                                                borderRadius:
                                                    BorderRadius.circular(8),
                                              ),
                                              child: DropdownButton<String>(
                                                underline: Container(),
                                                isExpanded: true,
                                                hint: Text(
                                                  _selectedDay ?? 'Select Day',
                                                  style: const TextStyle(
                                                      color: Colors.white),
                                                ),
                                                items: _days.map((String day) {
                                                  return DropdownMenuItem(
                                                      value: day,
                                                      child: Text(day));
                                                }).toList(),
                                                onChanged: (newValue) {
                                                  setState(() {
                                                    _selectedDay = newValue;
                                                  });
                                                },
                                              ),
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            // Get Schedule Button
                                            ElevatedButton(
                                              style: ElevatedButton.styleFrom(
                                                backgroundColor:
                                                    Colors.blueAccent,
                                              ),
                                              onPressed: _isFetchingSchedules
                                                  ? null
                                                  : _fetchSchedules,
                                              child: const Text('Get Schedule'),
                                            ),
                                            const SizedBox(
                                              height: 10,
                                            ),
                                            // Schedules List
                                            _schedules.isEmpty
                                                ? Center(
                                                    child: Text(
                                                      _errorMessage ??
                                                          'No schedules available',
                                                      style: const TextStyle(
                                                          color:
                                                              Colors.white70),
                                                    ),
                                                  )
                                                : SingleChildScrollView(
                                                    child: Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors
                                                            .transparent
                                                            .withOpacity(0.8),
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(20),
                                                      ),
                                                      child: ListView.builder(
                                                        shrinkWrap: true,
                                                        physics:
                                                            const NeverScrollableScrollPhysics(),
                                                        itemCount:
                                                            _schedules.length,
                                                        itemBuilder:
                                                            (context, index) {
                                                          Schedule schedule =
                                                              _schedules[index];
                                                          return ListTile(
                                                            title: Text(
                                                              '${schedule.fromArea} to ${schedule.toArea}',
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white),
                                                            ),
                                                            subtitle: Text(
                                                              'Day: ${schedule.day}\nTimes: ${schedule.times.join(", ")}\nPrice: R${schedule.price}',
                                                              style: const TextStyle(
                                                                  color: Colors
                                                                      .white70),
                                                            ),
                                                            trailing:
                                                                ElevatedButton(
                                                              style:
                                                                  ElevatedButton
                                                                      .styleFrom(
                                                                backgroundColor:
                                                                    Colors
                                                                        .blueAccent,
                                                              ),
                                                              onPressed: () =>
                                                                  _navigateToBuyTicketPage(
                                                                      schedule),
                                                              child: const Text(
                                                                  'Buy Ticket'),
                                                            ),
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ),
                                          ],
                                        ),
                                      ),
                                    ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

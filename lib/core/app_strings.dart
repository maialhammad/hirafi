import 'package:flutter/material.dart';

// اللغة الحالية، وتغييرها بيعيد بناء التطبيق
final ValueNotifier<Locale> appLocale = ValueNotifier(const Locale('ar'));

const Map<String, Map<String, String>> _strings = {
  'app_name': {'ar': 'حِرفي', 'en': 'Hirafi'},
  'login':    {'ar': 'تسجيل الدخول', 'en': 'Login'},
  'signup':   {'ar': 'إنشاء حساب', 'en': 'Sign Up'},
  'email':    {'ar': 'البريد الإلكتروني', 'en': 'Email'},
  'password': {'ar': 'كلمة المرور', 'en': 'Password'},
  'full_name':{'ar': 'الاسم الكامل', 'en': 'Full Name'},
  'fill_all': {'ar': 'الرجاء تعبئة كل الحقول', 'en': 'Please fill in all fields'},
  'home':     {'ar': 'الرئيسية', 'en': 'Home'},
  'my_account':{'ar': 'حسابي', 'en': 'My Account'},
  'save':     {'ar': 'حفظ', 'en': 'Save'},
  'cancel':   {'ar': 'إلغاء', 'en': 'Cancel'},
  'edit':     {'ar': 'تعديل', 'en': 'Edit'},
  'delete':   {'ar': 'حذف', 'en': 'Delete'},
  'back':     {'ar': 'رجوع', 'en': 'Back'},
  'search':   {'ar': 'بحث', 'en': 'Search'},
  'language': {'ar': 'اللغة', 'en': 'Language'},
  
  'welcome':  {'ar': 'أهلاً بك في حرفي', 'en': 'Welcome to Hirafi'},
  'loading':  {'ar': 'جاري التحميل...', 'en': 'Loading...'},
  'success':  {'ar': 'تم بنجاح', 'en': 'Success'},
  'error':    {'ar': 'حدث خطأ', 'en': 'An error occurred'},
  'no_data':  {'ar': 'لا توجد بيانات', 'en': 'No data available'},
  'try_again':{'ar': 'حاول مرة أخرى', 'en': 'Try Again'},
  'profile': {'ar': 'الملف الشخصي', 'en': 'Profile'},
  'edit_profile': {'ar': 'تعديل الملف الشخصي', 'en': 'Edit Profile'},
  'account_settings': {'ar': 'إعدادات الحساب', 'en': 'Account Settings'},
  'change_password': {'ar': 'تغيير كلمة المرور', 'en': 'Change Password'},
  'craftsmen': {'ar': 'الحرفيون', 'en': 'Craftsmen'},
  'find_craftsman': {'ar': 'ابحث عن حرفي', 'en': 'Find a Craftsman'},
  'craftsman_details': {'ar': 'تفاصيل الحرفي', 'en': 'Craftsman Details'},
 
  'profession': {'ar': 'المهنة', 'en': 'Profession'},
  'category': {'ar': 'التخصص', 'en': 'Category'},
  'experience': {'ar': 'الخبرة', 'en': 'Experience'},
  'hourly_price': {'ar': 'السعر لكل ساعة', 'en': 'Hourly Rate'},
  'call': {'ar': 'اتصال', 'en': 'Call'},
  'contact': {'ar': 'تواصل', 'en': 'Contact'},
  'no_craftsmen': {'ar': 'لا يوجد حرفيون حالياً', 'en': 'No craftsmen available'},
  
  'plumbing': {'ar': 'السباكة', 'en': 'Plumbing'},
  'electrical': {'ar': 'الكهرباء', 'en': 'Electrical'},
  'carpentry': {'ar': 'النجارة', 'en': 'Carpentry'},
  'painting': {'ar': 'الدهان', 'en': 'Painting'},
  'ac_repair': {'ar': 'صيانة التكييف', 'en': 'AC Repair'},
  'cleaning': {'ar': 'التنظيف', 'en': 'Cleaning'},
  
  'bookings': {'ar': 'الحجوزات', 'en': 'Bookings'},
  'my_bookings': {'ar': 'طلباتي', 'en': 'My Bookings'},
  'create_booking': {'ar': 'إنشاء حجز', 'en': 'Create Booking'},
  'booking_details': {'ar': 'تفاصيل الحجز', 'en': 'Booking Details'},
  'booking_date': {'ar': 'تاريخ الحجز', 'en': 'Booking Date'},
  'booking_time': {'ar': 'وقت الحجز', 'en': 'Booking Time'},
  'booking_status': {'ar': 'حالة الحجز', 'en': 'Booking Status'},
  'pending': {'ar': 'قيد الانتظار', 'en': 'Pending'},
  'accepted': {'ar': 'مقبول', 'en': 'Accepted'},
  'rejected': {'ar': 'مرفوض', 'en': 'Rejected'},
  'completed': {'ar': 'مكتمل', 'en': 'Completed'},
  'cancelled': {'ar': 'ملغي', 'en': 'Cancelled'},
  'reschedule': {'ar': 'إعادة جدولة', 'en': 'Reschedule'},

  'chat': {'ar': 'المحادثة', 'en': 'Chat'},
  'messages': {'ar': 'الرسائل', 'en': 'Messages'},
  'type_message': {'ar': 'اكتب رسالة...', 'en': 'Type a message...'},

  'reviews': {'ar': 'التقييمات', 'en': 'Reviews'},
  'rating': {'ar': 'التقييم', 'en': 'Rating'},
  'write_review': {'ar': 'اكتب تقييمك', 'en': 'Write a Review'},

  'notifications': {'ar': 'الإشعارات', 'en': 'Notifications'},
  'no_notifications': {
    'ar': 'لا توجد إشعارات',
    'en': 'No notifications',
  },

  'complaints': {'ar': 'الشكاوى', 'en': 'Complaints'},
  'submit_complaint': {'ar': 'إرسال شكوى', 'en': 'Submit Complaint'},
};


extension Tr on BuildContext {
  String tr(String key) {
    final lang = Localizations.localeOf(this).languageCode;
    return _strings[key]?[lang] ?? key;
  }
}
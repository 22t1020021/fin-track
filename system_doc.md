# System Design: Smart Wallet & Crypto Tracker (Flutter Web)
Tên ứng dung: Fin Track

## 1. Kiến trúc tổng thể (Architecture)

Để đảm bảo ứng dụng dễ bảo trì và mở rộng, chúng ta sẽ sử dụng kiến trúc **Clean Architecture** kết hợp với **Riverpod** để quản lý trạng thái (State Management).

* **Presentation Layer:** Widgets, UI Screens, Providers.
* **Domain Layer:** Models, Entities, Repositories Interfaces.
* **Data Layer:** API Services, Local Database (Hive), Repository Implementations.

## 2. Công nghệ sử dụng (Tech Stack)

* **Frontend:** Flutter Framework (Channel Stable).
* **State Management:** `flutter_riverpod` (Tối ưu cho việc lắng nghe giá crypto thay đổi).
* **Local Database:** `Hive` (Lựa chọn số 1 cho Web vì hiệu suất cao và hỗ trợ NoSQL tốt hơn sqflite trên trình duyệt).
* **Charts:** `fl_chart`.
* **API:**
* CoinGecko API (Giá coin, Market Cap).
* ExchangeRate API (Chuyển đổi USD -> VND và ngược lại).


* **Networking:** `dio` (Hỗ trợ interceptors và quản lý lỗi tốt hơn http).

---

## 3. Thiết kế Cơ sở dữ liệu (Hive Boxes)

Vì chạy trên Web, chúng ta sẽ tổ chức dữ liệu thành các **Boxes** (tương đương với Table):

### Box: `settings_box`

* `base_currency`: String (VND/USD).
* `theme_mode`: String (Light/Dark).

### Box: `expense_box`

* `id`: String (UUID).
* `type`: String (Income/Expense).
* `amount`: Double.
* `category`: String (Food, Salary, Shopping...).
* `date`: DateTime.
* `note`: String.

### Box: `portfolio_box`

Lưu trữ danh mục đầu tư crypto cá nhân.

* `coin_id`: String (ví dụ: 'bitcoin').
* `amount`: Double (Số lượng sở hữu).
* `avg_buy_price`: Double (Giá mua trung bình để tính lãi/lỗ).

---

## 4. Thiết kế các màn hình (Screen Details)

### Màn hình 1: Dashboard (Tổng quan)

Đây là màn hình mặc định khi vào app.

* **Widget Tổng tài sản:** Hiển thị số dư = (Tiền mặt + Giá trị Crypto quy đổi).
* **Mini Chart:** Một biểu đồ đường đơn giản thể hiện biến động tổng tài sản trong 7 ngày gần nhất.
* **Quick Action:** Nút thêm nhanh chi tiêu hoặc thêm giao dịch mua coin.
* **Top 3 Crypto:** Hiển thị 3 đồng coin trong danh mục có biến động % cao nhất.

### Màn hình 2: Market (Thị trường)

* **Search bar:** Tìm kiếm coin theo tên hoặc symbol.
* **List View:** Danh sách các đồng coin từ CoinGecko (Pagination: 50 coin/trang).
* Cột: Tên (Logo), Giá hiện tại, Biến động 24h (Xanh/Đỏ), Market Cap.


* **Detail Overlay:** Khi click vào một đồng coin, mở một side-drawer (để tận dụng không gian Web) hiển thị biểu đồ nến (Candlestick) và các thông số ATH, ATL.

### Màn hình 3: Expense Manager (Quản lý chi tiêu)

* **Layout:** Chia làm 2 cột.
* Cột trái: Danh sách lịch sử giao dịch (có lọc theo tháng/năm).
* Cột phải: Biểu đồ hình tròn (Pie Chart) phân bổ chi tiêu theo hạng mục (Category).


* **Tính năng:** CRUD (Thêm, sửa, xóa) giao dịch chi tiêu.

### Màn hình 4: Portfolio (Danh mục đầu tư)

Màn hình này "sâu" nhất về mặt logic.

* **Asset List:** Hiển thị các coin bạn đang giữ.
* **Logic tính toán:** * `Current Value = Amount * Real-time Price`.
* `Profit/Loss = (Current Price - Avg Buy Price) * Amount`.


* **Visual:** Biểu đồ phân bổ danh mục (ví dụ: BTC chiếm 50%, ETH 30%...).

### Màn hình 5: Analytics (Phân tích chuyên sâu)

* **Bar Chart:** So sánh Thu nhập vs Chi tiêu theo từng tháng.
* **Investment Growth:** Biểu đồ đường so sánh tốc độ tăng trưởng của tài sản đầu tư so với tiết kiệm thông thường.

---

## 5. Xử lý logic đặc thù cho Web (Web Optimization)

### A. Responsive Layout

Sử dụng `NavigationRail` (Sidebar) thay vì `BottomNavigationBar` khi chiều rộng màn hình > 600px.

```dart
Scaffold(
  body: Row(
    children: [
      if (isWeb) SideNavigationRail(), 
      Expanded(child: MainContent()),
    ],
  ),
);

```

### B. Caching & Rate Limiting

CoinGecko bản miễn phí giới hạn 10-30 requests/phút.

* **Logic:** Lưu dữ liệu API vào biến `State` và chỉ fetch lại sau mỗi 60 giây hoặc khi người dùng nhấn nút Refresh thủ công.
* **Debounce Search:** Khi tìm kiếm coin, đợi người dùng ngừng gõ 500ms mới gọi API.

### C. CORS Policy (Lưu ý quan trọng)

Khi chạy Flutter Web, bạn có thể gặp lỗi CORS khi gọi API.

* **Giải pháp:** Trong quá trình phát triển (Local), chạy lệnh:
`flutter run -d chrome --web-renderer html --web-browser-flag "--disable-web-security"`

---

## 6. Luồng dữ liệu (Data Flow Example)

1. Người dùng mở app.
2. `InitProvider` kiểm tra `settings_box` để lấy đơn vị tiền tệ (VND).
3. `CryptoProvider` gọi API CoinGecko lấy giá BTC/ETH... theo VND.
4. `PortfolioProvider` lấy số lượng coin từ `portfolio_box`, nhân với giá mới nhất để tính tổng tài sản.
5. `UI` lắng nghe (watch) các Provider này và vẽ biểu đồ `fl_chart`.

---

+++
title = "TechShare: Từ giả lập đến Native Execution với AI-assisted Reverse Engineering"
author = ["Chop Tr (chop.dev)"]
description = "Tìm hiểu về giả lập Nintendo Switch, Native Execution và Static Recompilation thông qua nxnative và hệ sinh thái liên quan. Chia sẻ trải nghiệm ứng dụng AI vào Reverse Engineering, tối ưu hiệu năng trên chip Exynos và tích lũy kiến thức qua quá trình thực nghiệm."
date = 2026-12-15T00:00:00+07:00
tags = ["Gaming", "Emulation", "Nintendo Switch", "Reverse Engineering", "AI", "Native Execution", "Recompilation", "nxnative"]
draft = false
+++

## Intro

Xin chào các bạn, Chop trở lại với một video mới.

Video lần này là về trải nghiệm hobby cuối tuần xây 1 cái Switch library game cho con chơi Switch game trên tất cả các thiết bị mà mình có thể chơi cùng con. Và những kiến thức xung quanh mà mình tổng hợp được về ngành game.

Giới thiệu nhanh thì Nintendo Switch là nền tảng máy chơi game với các tựa game nổi tiếng và rất thân thiện với trẻ em như Mario, Pokemon, Zelda, Kirby.

![Nintendo Switch 2 kết nối với TV](nintendo-switch.png)

Máy game thì rất gọn nhẹ và linh động. Có thể mang theo để chơi bất kỳ lúc nào và có thể gắn vào dock để cắm vào TV chơi.

Nó có hệ sinh thái rất lớn với 157 triệu máy Switch 1 và 26.35 triệu máy Switch 2 được bán ra (tính tới thời điểm này).

Về thị phần thì Nintendo cạnh tranh trực tiếp với Sony và Microsoft.

![Biểu đồ so sánh ngành game, điện ảnh và âm nhạc](entertainment-revenue.png)

Nghiên cứu sơ qua thì mới biết ngành game này gấp mấy lần các ngành giải trí khác như Cinema, Music.

Gấp 5~6 lần cinema, gấp 6~7 lần music.

Chỉ có Streaming là ngang ngang với Gaming. Tính năm 2025 thì Gaming được $200B, còn Streaming $157B.

Note: $203B thì phần lớn là mobile game tới 54%, PC chiếm $44.5B - 22%, còn console là $47.9B khoản 23.65% trong miếng bánh / tầm ngang ngang với Cinema và Music.

![Doanh thu game năm 2025 theo nền tảng: di động, PC và console](gaming-revenue.png)

Ok con dê. Intro nghe vài "Billion" vài "Trillion" cho nó sướng tai còn mình thì chủ yếu hiểu biết về tech thôi nên thôi quay lại trọng tâm tech ha.

Gần đây thì có trend AI hacking và reverse engineer, mình cũng dành chút thời gian tìm hiểu và áp dụng thử. Mục đích là để học hỏi và hiểu thêm về tech.

Thì trong khoản 1 tháng vừa rồi cuối tuần nào mình cũng mày mò các áp giả lập Nintendo để thử hand on. Giờ mình muốn chia sẻ những gì mà mình tìm hiểu được.

## Emulator / Translator / Recompilation

### Bức tranh tổng quan

Đầu tiên thì câu hỏi đặt ra là: Làm sao một con game được build để chạy trên Nintendo có thể chạy được trên Windows, macOS hay thậm chí là Android?

Về cơ bản thì mỗi hệ máy đều có một bộ hardware architecture, instruction set, memory layout và system interface riêng. Game được build với assumption là nó sẽ chạy trên cái environment đó.

Ví dụ:

- Nintendo 3DS sử dụng ARM.
- Nintendo Switch sử dụng ARM64.
- PC thì phần lớn sử dụng x86-64.

Giờ làm sao để một thằng CPU x86-64 hiểu được những instruction vốn được viết cho một thằng  ARM64? Rồi chưa kể đến GPU, audio, memory, input, filesystem và một đống hardware component khác.

Thì đây là lúc những concept như Emulation, Translation và Recompilation xuất hiện.

### Hệ sinh thái Game Emulator

Cách tiếp cận cơ bản nhất khi xây dựng một emulator là tái tạo behavior của hardware gốc bằng software.

Thay vì cần phải có một con Nintendo thật để chạy game, chúng ta có thể sử dụng software để mô phỏng behavior của những hardware component bên trong nó.

Về mặt concept, một emulator thường bao gồm những thành phần như:

- CPU Emulation: Xử lý instruction, register, program counter.
- GPU Emulation: Xử lý graphics command, shader, texture và rendering.
- Memory Emulation: Mô phỏng memory layout và memory access.
- Audio Emulation: Tái tạo quá trình xử lý âm thanh.
- System Emulation: Xử lý OS service, interrupt, timing và các hardware interaction.
- Input Mapping: Map keyboard, mouse hoặc controller của host machine sang input của console.

Nói cách khác, chúng ta cần xây dựng một virtual execution environment có behavior đủ giống với environment gốc để game có thể chạy được.

Nghe thì đơn giản vậy thôi, chứ việc reverse engineer và tái tạo chính xác behavior của cả một hệ máy thực sự là một engineering problem khá khủng.

Trong số những thành phần kể trên, có một phần mà mình muốn xoáy sâu hơn: CPU Emulation, cụ thể là cách emulator execute machine code của game gốc.

Một trong những cách tiếp cận truyền thống nhất để giải quyết bài toán này là sử dụng Interpreter.

#### Interpretation

```text
+---------------+     +---------------+     +---------------+
|               |     |               |     |               |
|  Game Binary  |---->|  Interpreter  |---->|   Host CPU    |
|               |     |               |     |               |
+---------------+     +---------------+     +---------------+

+-----------------------------------------------------------+
|         Decode và xử lý instruction trong runtime         |
+-----------------------------------------------------------+
```

Về cơ bản, Interpreter sẽ đọc từng instruction của guest CPU, decode instruction đó, sau đó thực hiện những operation tương ứng để reproduce behavior của nó trên host machine.

Quá trình này được lặp đi lặp lại trong suốt thời gian game chạy.

Vấn đề là nếu một đoạn code được execute hàng nghìn, thậm chí hàng triệu lần, Interpreter vẫn phải liên tục thực hiện quá trình decode và dispatch những instruction tương tự.

Vậy liệu chúng ta có thể loại bỏ phần công việc bị lặp lại này không?

#### JIT – Dynamic Recompilation

Thay vì mỗi lần gặp một instruction lại phải decode rồi xử lý nó từ đầu, tại sao chúng ta không translate cả một block instruction thành native machine code của host CPU ngay từ lần đầu tiên?

Sau đó cache đoạn code đã được translate để reuse trong những lần execution tiếp theo.

Đây chính là concept của Dynamic Binary Translation (DBT), một kỹ thuật mà trong giới emulator thường được gọi là Dynamic Recompilation, hay JIT Recompilation.

Một translation pipeline có thể trông như sau:

```text
ARM64 Machine Code
        |
        v
Intermediate Representation (IR)
        |
        v
x86-64 Machine Code
        |
        v
Execution
```

Khi game chạy tới một block instruction chưa được translate, emulator sẽ compile block đó sang native machine code của host CPU và lưu kết quả vào code cache.

Những lần sau, nếu block đó vẫn còn valid, emulator có thể reuse đoạn native code đã được generate thay vì phải decode và xử lý lại từng instruction.

Cách tiếp cận này giúp giảm đáng kể execution overhead so với Interpreter, đặc biệt đối với những đoạn code được execute thường xuyên.

Tất nhiên, performance gain cũng đi kèm với engineering complexity.

Thay vì chỉ cần reproduce behavior của từng instruction, chúng ta bắt đầu phải quan tâm đến những vấn đề như register allocation, code generation, code cache, control flow, memory mapping, exception handling, self-modifying code, v.v.

Đến đây, nếu nhìn lại architecture của emulator, chúng ta sẽ nhận ra rằng một phần của nó thực chất đang hoạt động giống như một compiler.

Chỉ khác là thay vì compile source code trước khi chương trình chạy, nó đang compile machine code ngay trong quá trình execution.

Và điều này dẫn tới một câu hỏi khá tự nhiên:

Nếu cuối cùng chúng ta cũng phải translate machine code, tại sao không thực hiện toàn bộ quá trình đó trước khi game chạy?

Hay nói đơn giản hơn, sao không recompile hết một lèo?

#### Static Recompilation

Nếu Dynamic Recompilation thực hiện quá trình translation trong runtime, thì Static Recompilation sẽ cố gắng đưa phần lớn công việc đó về trước runtime, tức là tại build time.

```text
Game Binary
     |
     v
Static Analysis
     |
     v
Recompiler
     |
     v
Host Executable
```

Thay vì đợi game chạy tới một block instruction rồi mới translate nó, chúng ta có thể phân tích game binary trước, xác định các đoạn code có thể recompile, sau đó translate chúng sang C/C++, Intermediate Representation (IR) hoặc một dạng code phù hợp.

Từ đó, chúng ta có thể sử dụng một compiler toolchain để generate executable cho target platform.

Một số project khá thú vị đi theo hướng này là N64Recomp và Zelda64Recomp.

Điểm đặc biệt của cách tiếp cận này là chúng ta không nhất thiết phải recover lại toàn bộ original source code của game.

Mục tiêu của Static Recompilation không phải là tái tạo chính xác đoạn source code mà developer đã viết, mà là preserve semantics của machine code được generate từ đoạn source code đó.

Miễn là code sau khi được recompile có behavior tương đương với code gốc thì về mặt execution, là đã giải quyết được một phần quan trọng của bài toán.

Tuy nhiên, Static Recompilation cũng có những challenge riêng. Vì không có đầy đủ runtime information tại thời điểm phân tích binary, việc xác định control flow, indirect jump, code và data boundary, hay những đoạn code được generate hoặc modify trong runtime có thể trở nên phức tạp hơn đáng kể.

Quan trọng hơn, việc recompile thành công CPU instruction không đồng nghĩa với việc chúng ta đã port thành công cả một game.

Game vẫn được thiết kế để chạy trong execution environment của hệ máy gốc, với hàng loạt dependency liên quan tới hardware, graphics, audio, memory, OS service và runtime behavior.

Những dependency này vẫn cần được emulate, translate hoặc reimplement bằng một runtime layer phù hợp.

Nói cách khác, Static Recompilation không nhất thiết loại bỏ nhu cầu emulation. Nó chủ yếu thay đổi cách thức và thời điểm mà CPU code được translate và execute.

Điều này cũng dẫn mình tới một câu hỏi rộng hơn về bản chất của những project nằm trong hệ sinh thái này.

#### Emulator / Translator / Recompiler

Khi nhìn vào những project trên, ranh giới giữa Emulator, Translator và Recompiler đôi khi không thực sự rõ ràng.

Lý do là ba concept này không đại diện cho ba cách tiếp cận hoàn toàn loại trừ lẫn nhau. Thay vào đó, chúng mô tả những bài toán khác nhau tại những abstraction level khác nhau.

- Emulator: Giải quyết bài toán tái tạo behavior của execution environment.
- Translator: Giải quyết bài toán chuyển đổi giữa hai architecture, representation hoặc interface mà vẫn preserve những semantics cần thiết.
- Recompiler: Giải quyết bài toán generate lại executable code từ code đã tồn tại, thường nhằm mục đích execute nó trên một target architecture hoặc platform khác.

Một emulator hoàn toàn có thể chứa CPU Recompiler, GPU Translator và hàng loạt High-Level Emulation (HLE) implementation bên trong cùng một architecture.

Tương tự, một game được Static Recompile vẫn có thể phụ thuộc vào một runtime layer để emulate hoặc reimplement những functionality của hệ máy gốc.

Sự khác biệt nằm ở scope của bài toán mà mỗi component đang giải quyết, chứ không nhất thiết nằm ở việc chúng thuộc về những architecture hoàn toàn khác nhau.

## Hands-on: Anatomy of a Nintendo Emulator

Rồi, lý thuyết nhiêu đó chắc cũng đủ rồi. Giờ chúng ta thử nhìn vào anatomy của một con Nintendo Switch Emulator xem bên trong nó có những gì.

```text
              +-----------------------------------+
              |       Nintendo Switch Game        |
              |        Guest application          |
              +-----------------------------------+
                                |
           +--------------------+--------------------+
           |                    |                    |
+ - - - - -|- - - - - - - - - - |- - - - - - - - - - |- - - - - +
|                                                               |
|                           Emulator                            |
|                                                               |
| +-----------------+  +-----------------+  +-----------------+ |
| |       CPU       |  |       GPU       |  |     System      | |
| |   Translation   |  |   Translation   |  |    Emulation    | |
| |   ARM64 -> x86  |  |  Shaders / API  |  |   OS services   | |
| +--------+--------+  +--------+--------+  +--------+--------+ |
|          |                    |                    |          |
+ - - - - -|- - - - - - - - - - |- - - - - - - - - - |- - - - - +
           |                    |                    |
           v                    v                    v
+---------------------------------------------------------------+
|                         Host Machine                          |
|                                                               |
| +-----------------+  +-----------------+  +-----------------+ |
| |   Native CPU    |  |   Native GPU    |  |     Host OS     | |
| +-----------------+  +-----------------+  +-----------------+ |
+---------------------------------------------------------------+
```

Nintendo Switch sử dụng ARM64 CPU và NVIDIA GPU, trong khi PC của mình có thể sử dụng một hardware architecture hoàn toàn khác.

Thế thì khi mình load một con game vào emulator và bấm Play, chuyện gì thực sự xảy ra đằng sau?

### CPU – Instruction Translation

Game chứa những Switch ROM machine instruction được compile cho ARM64, nhưng giả sử PC của mình lại chạy x86-64.

Emulator cần translate những instruction này sang instruction mà host CPU có thể hiểu được.

Guest Machine Code → Intermediate Representation (IR) → Host Machine Code.

Anh em nào từng tìm hiểu về Compiler Design chắc sẽ thấy architecture này khá quen thuộc. Về bản chất, là cần compile lại một thứ đã được compile trước đó, chỉ khác là target architecture đã thay đổi.

### GPU – Graphics Translation

CPU chạy được rồi nhưng chưa chắc đã thấy hình.

Game được viết với expectation là nó đang giao tiếp với GPU của Nintendo Switch. Emulator cần một graphics translation layer để chuyển đổi GPU command, shader và resource sang những graphics API như Vulkan, OpenGL hay Metal.

Đây cũng là một trong những lý do tại sao khi chơi game trên emulator đôi khi mình gặp shader compilation stutter, visual glitch hoặc behavior khác nhau giữa NVIDIA và AMD.

### System & Runtime

Ngoài CPU và GPU thì game vẫn cần một operating environment để hoạt động.

Game cần allocate memory, đọc file, tạo thread, nhận input, phát audio và communicate với những system service của Nintendo Switch.

Emulator cần reproduce những interface và behavior đó trên host OS.

### Putting Everything Together

Nếu đơn giản hóa thì mình có thể nhìn một modern Nintendo Emulator như sự kết hợp của ba nhóm component chính:

- CPU Translation: Giúp game execute được logic.
- GPU Translation: Giúp game render được hình ảnh.
- System Emulation: Cung cấp environment để game hoạt động.

Điểm thú vị là mình không nhất thiết phải reproduce toàn bộ implementation của hệ máy gốc. Thứ mình cần reproduce là những behavior mà game phụ thuộc vào.

Nhưng để reproduce được behavior của một hệ thống thì trước tiên mình phải hiểu hệ thống đó hoạt động như thế nào.

Nếu mình không có original source code, cũng không có đầy đủ documentation thì sao?

Đây là lúc Reverse Engineering kết hợp với AI bắt đầu trở nên thú vị.

## AI-assisted Reverse Engineering

Nãy giờ mình nói về emulator theo hướng truyền thống. Nhưng có một hướng tiếp cận khác khá thú vị, và đây cũng là thứ khiến mình dành mấy cái cuối tuần vừa rồi để mày mò.

Đó là project nxnative.

### What if we don't need to emulate the CPU?

Quay lại architecture của Nintendo Switch một chút.

Nintendo Switch sử dụng ARM64. Apple Silicon sử dụng ARM64. Phần lớn Android device hiện nay cũng sử dụng ARM64.

Thế thì tại sao mình phải translate ARM64 instruction sang ARM64 trong khi host CPU vốn đã hiểu được instruction set đó rồi?

Liệu mình có thể cho game execute trực tiếp trên host CPU và chỉ xử lý những phần không compatible hay không?

Đây chính là hướng tiếp cận của nxnative.

Thay vì emulate toàn bộ hệ thống, project tập trung vào:

- Binary Rewriting: Điều chỉnh những phần machine code cần thiết để chạy trên host environment.
- Graphics Translation: Chuyển đổi graphics interface sang Metal.
- System Compatibility Layer: Cung cấp những OS service mà game cần.

Phần lớn CPU instruction của game được execute trực tiếp trên Apple Silicon.

Concept này có phần tương đồng với Wine trên Linux. Tất nhiên cùng ARM64 không có nghĩa là cứ copy binary qua là chạy được. Mình vẫn phải xử lý sự khác biệt về ABI, memory layout, system call và graphics API.

### Sự hình thành của một ecosystem mới

Từ nxnative và những technical research liên quan, community bắt đầu phát triển thêm những project khác:

- NX2Apple: Đưa toolchain của nxnative vào một application có GUI, đơn giản hóa quá trình build và quản lý game trên Apple ecosystem.
- Banana Native: Mang concept native execution sang Android, sử dụng Vulkan thay cho Metal.
- Peanuts Native: Phát triển từ Banana Native, mở rộng khả năng hỗ trợ game và gaming handheld trên Android.
- Longshot: Đi theo hướng Static Recompilation, chuyển đổi ARM64 machine code sang C để build thành native executable cho PC, đồng thời tham khảo những nghiên cứu về graphics từ nxnative.

Cái thú vị là những project này không nhất thiết phải build mọi thứ from scratch. Chúng có thể reuse knowledge, implementation và tooling từ những project đi trước.

### AI nằm ở đâu trong quá trình này?

Khi tìm hiểu source code và development workflow của những project này thì có một thứ khá thú vị.

AI agent không chỉ được sử dụng để generate code mà còn tham gia vào chính quá trình research, reverse engineering và debugging.

Ví dụ nxnative có hẳn AGENTS.md và documentation hướng dẫn agent phân tích binary, debug và bring up game mới. Hay như Banana Native, tác giả cũng chia sẻ về việc sử dụng Claude trong quá trình development.

Đây không còn đơn thuần là vibe coding một cái CRUD application nữa.

AI đang được đưa vào một domain mà mình phải làm việc với machine code, CPU register, memory address, graphics pipeline và những interface không có đầy đủ documentation.

### AI-assisted Reverse Engineering Workflow

Giả sử mình muốn support một con game mới. Game build thành công nhưng launch lên thì chỉ thấy black screen.

Vấn đề nằm ở CPU, memory, system service hay graphics?

Mình có thể cho AI agent access vào source code, disassembly, runtime log và documentation để hỗ trợ quá trình investigation.

Workflow về cơ bản sẽ là:

Observe → Analyze → Hypothesize → Implement → Validate → Document.

Nếu hypothesis sai thì tiếp tục iterate.

Đây vẫn là debugging workflow truyền thống, chỉ khác là một phần công việc research, analysis và implementation giờ có thể được delegate cho AI agent.

### Knowledge Accumulation – Personal Case Study

Bản thân mình cũng áp dụng concept tương tự. Mình có maintain một cái private repo tên là SwitchLibrary.

Repo này chủ yếu để lưu trữ, tổng hợp những technical documentation từ các project kể trên, kết hợp với những research, experiment và note riêng cho use case của mình.

Ví dụ hiện tại mình đang tận dụng một con Samsung Galaxy S21 Ultra để làm máy chơi game.

Vấn đề là con máy này sử dụng chip Exynos. So với những device sử dụng Snapdragon, lượng documentation và community research liên quan đến Nintendo Switch emulation mà mình tìm được khá hạn chế.

Thế nên nhiều thứ mình không thể đơn giản là follow một cái guide có sẵn.

Mình dành khoảng hai ngày để cùng AI research, tìm hiểu hardware constraint, phân tích những configuration khác nhau, thử nghiệm rồi benchmark.

Cuối cùng mình cũng optimize được môi trường chạy game Kirby và Pokémon Legends: Arceus lên khoảng 30 FPS bằng cách chấp nhận một số trade-off về visual quality để đổi lấy performance.

30 FPS thì cũng không có gì quá ghê gớm. Nhưng cái đáng nói ở đây là quá trình để đạt được nó.

Với một người không có nhiều kinh nghiệm về emulator development như mình, nếu tự research và mày mò theo cách truyền thống thì chắc chắn sẽ phải bỏ ra nhiều thời gian hơn rất nhiều.

Sau mỗi experiment, mình lại document những thứ đã tìm hiểu được vào SwitchLibrary, từ hardware constraint, configuration, performance trade-off cho tới những approach đã thử nhưng không hiệu quả.

Lần sau khi muốn optimize một con game khác trên cùng device, AI agent đã có sẵn context về những experiment trước đó mà không cần research lại từ đầu.

Đây là thứ mình thấy có value hơn cả việc đơn thuần generate code bằng AI.

Mỗi experiment không chỉ tạo ra một kết quả, mà còn đóng góp thêm knowledge cho những experiment tiếp theo.

### So, what actually changed?

```text
+-------------------+
|    Unfamiliar     |
| Technical Domain  |
+---------+---------+
          |
          v
+-------------------+
|    AI-assisted    |
|    Exploration    |
+---------+---------+
          |
          v
+-------------------+
|   Experiment &    |
|    Validation     |
+---------+---------+
          |
          v
+-------------------+
|     Knowledge     |
|   Accumulation    |
+---------+---------+
          |
          v
+-------------------+
| Expanded Domain   |
|    Capability     |
+-------------------+
```

Reverse Engineering không mới.

Native Execution, Binary Translation, Static Recompilation hay Compatibility Layer cũng đều không mới.

Cái mới ở đây là cách mình có thể tiếp cận và thực hiện những công việc đó với sự hỗ trợ của AI.

AI không làm biến mất complexity của bài toán, nhưng nó có thể giảm đáng kể entry barrier và manual effort.

Và theo mình, đây mới là một trong những application của AI đáng để anh em làm tech dành thời gian tìm hiểu.

Không chỉ dùng AI để build những thứ mình đã biết cách build nhanh hơn, mà còn dùng AI để explore những domain mà trước đây mình chưa đủ knowledge, experience hoặc thời gian để tiếp cận.

## Q&A

### 1. Fundamental Concepts

#### Q1. Emulator, Translator và Recompiler khác nhau như thế nào?

Suggested answer:

Thực ra ba concept này không mutually exclusive mà nằm ở những abstraction level khác nhau.

- Emulator: Reproduce behavior của một execution environment.
- Translator: Chuyển đổi giữa hai architecture, representation hoặc interface.
- Recompiler: Generate lại executable code từ code đã tồn tại.

Một emulator hoàn toàn có thể sử dụng cả CPU Recompiler, GPU Translator và System Emulation bên trong cùng một architecture.

Nên thay vì hỏi một project là emulator hay translator, mình nghĩ câu hỏi chính xác hơn là project đó đang giải quyết bài toán compatibility ở layer nào.

#### Q2. Interpreter, JIT và Static Recompilation khác nhau ở điểm nào?

```text
Interpreter

+---------------+     +---------------+     +---------------+
|               |     |               |     |               |
|  Guest Code   |---->|  Interpreter  |---->|   Host CPU    |
|               |     |               |     |               |
+---------------+     +---------------+     +---------------+
                             |
                             v
                  +-----------------------+
                  | Decode -> Execute     |
                  | Decode -> Execute     |
                  | Decode -> Execute     |
                  |         ...           |
                  +-----------------------+

          Repeated decoding and instruction dispatch
                       at runtime
```

```text
JIT / Dynamic Recompilation

                  +-------------------+
                  | Guest Instruction |
                  |       Block       |
                  +---------+---------+
                            |
                            v
                  +-------------------+
                  |   Cache Lookup    |
                  +---------+---------+
                            |
                +-----------+-----------+
                |                       |
            Cache Miss              Cache Hit
                |                       |
                v                       |
      +-------------------+             |
      |   JIT Compiler    |             |
      +---------+---------+             |
                |                       |
                v                       |
      +-------------------+             |
      | Generate & Cache  |             |
      | Native Code       |             |
      +---------+---------+             |
                |                       |
                +-----------+-----------+
                            |
                            v
                  +-------------------+
                  | Execute on Host   |
                  |       CPU         |
                  +-------------------+
```

```text
Static Recompilation

BUILD TIME
=============================================================

+--------------+     +--------------+     +--------------+
| Guest Binary |---->|   Static     |---->| Recompiler   |
|              |     |   Analysis   |     |              |
+--------------+     +--------------+     +------+-------+
                                                 |
                                                 v
                                          +--------------+
                                          | Host Compiler|
                                          +------+-------+
                                                 |
                                                 v
                                          +--------------+
                                          |     Host     |
                                          |  Executable  |
                                          +------+-------+
                                                 |
=================================================|===========
RUNTIME                                          |
                                                 v
                                          +--------------+
                                          |   Host CPU   |
                                          +--------------+

              Translate primarily at build time
```

Suggested answer:

Khác biệt chính nằm ở thời điểm và cách thức xử lý guest instruction.

||Interpreter|JIT|Static Recompilation|
|-|-|-|-|
|Translation time|Runtime|Runtime|Build time|
|Generated host code|Không bắt buộc|Có|Có|
|Runtime compilation overhead|Không|Có|Thấp hoặc không|
|Runtime adaptability|Cao|Cao|Phụ thuộc implementation|
|Engineering complexity|Thấp hơn|Cao|Cao|

Không có approach nào universally superior. Mỗi approach có trade-off riêng giữa performance, compatibility và engineering effort.

#### Q3. Tại sao không Static Recompile tất cả game thay vì sử dụng JIT?

Vì ở build time mình không có đầy đủ runtime information.

Ví dụ indirect branch, function pointer, dynamic code generation hoặc những trường hợp không dễ phân biệt code và data trong binary.

JIT có lợi thế là nó có thể observe execution tại runtime để biết những code path nào thực sự được sử dụng.

Static Recompilation chuyển phần lớn translation cost về build time, nhưng đồng thời đưa thêm complexity vào static analysis.

#### Q4. Static Recompilation có phải là decompile game về source code không?

Không nhất thiết.

Decompilation thường cố gắng reconstruct một higher-level representation có thể đọc và hiểu được.

Static Recompilation chủ yếu quan tâm đến việc preserve execution semantics để generate executable code cho target platform.

Code được generate có thể rất khác original source code nhưng vẫn reproduce đúng behavior của game.

#### Q5. Nếu CPU code đã được recompile thì tại sao vẫn cần emulation?

Vì CPU instruction chỉ là một phần của execution environment.

Game vẫn phụ thuộc vào graphics, audio, filesystem, memory management, threading, synchronization và OS services.

Recompile được CPU code không có nghĩa là port được toàn bộ application.

Đây chính là lý do Static Recompilation và Emulation vẫn có thể coexist trong cùng một project.

### 2. nxnative & Native Execution

Đây có thể là phần audience quan tâm nhất, vì nó liên quan trực tiếp đến technical motivation của nxnative.

#### Q6. Cùng ARM64 thì tại sao không chạy trực tiếp Nintendo Switch game trên MacBook?

```text
       Nintendo Switch                 Apple Silicon
  +------------------------+     +------------------------+
  |      Game Binary       |     |   Application Binary   |
  +------------------------+     +------------------------+

  +------------------------+     +------------------------+
  |      Horizon OS        | !=  |         macOS          |
  +------------------------+     +------------------------+

  +------------------------+     +------------------------+
  |       Guest ABI        | !=  |        Host ABI        |
  +------------------------+     +------------------------+

  +------------------------+     +------------------------+
  |    NVN / NVIDIA GPU    | !=  |   Metal / Apple GPU    |
  +------------------------+     +------------------------+

  +------------------------+     +------------------------+
  |  Guest Memory Layout   | !=  |   Host Memory Layout   |
  +------------------------+     +------------------------+

  +------------------------+     +------------------------+
  |       ARM64 ISA        | ==  |       ARM64 ISA        |
  +------------------------+     +------------------------+
                  |                         |
                  +------------+------------+
                               |
                     Compatible Base ISA

     Same Instruction Set != Same Execution Environment
```

Cùng instruction set chỉ giải quyết được một phần của compatibility problem.

ISA tương thích không đồng nghĩa với toàn bộ platform tương thích.

Nintendo Switch và Apple Silicon có cùng base ISA là ARM64, nhưng khác nhau về ABI, executable format, system call, memory layout, graphics interface và operating system.

nxnative đi theo hướng tận dụng những CPU instruction có thể execute trực tiếp, còn những interaction không compatible thì được xử lý thông qua Binary Rewriting và Compatibility Layer.

#### Q7. nxnative có thực sự được gọi là Native không?

Còn tùy mình đang sử dụng chữ Native ở abstraction level nào.

Ở CPU level, phần lớn compatible guest instruction có thể execute trực tiếp trên host CPU.

Nhưng ở system level, game vẫn cần compatibility layer để reproduce những behavior mà nó expect từ Nintendo Switch.

Nên cách gọi mình thấy phù hợp là:

Native CPU Execution with a Compatibility Layer.

Native execution không đồng nghĩa với zero emulation hay zero overhead.

#### Q8. Binary Rewriting là gì? Nó khác Binary Translation như thế nào?

Binary Rewriting là việc modify một existing binary để thay đổi hoặc adapt behavior của nó mà không cần original source code.

Binary Translation tập trung vào việc chuyển đổi code sang một representation hoặc instruction set khác.

Ví dụ trong trường hợp cùng ARM64, thay vì translate toàn bộ CPU instruction, mình có thể giữ nguyên những instruction compatible và điều chỉnh những phần phụ thuộc vào guest environment.

Hai concept này có thể overlap tùy implementation.

#### Q9. Nếu nxnative nhanh hơn emulator thì tại sao các emulator truyền thống không chuyển hết sang architecture này?

Native Execution có lợi thế rõ ràng khi guest và host có compatible ISA.

Nhưng nếu host là x86-64 còn guest là ARM64, mình không thể execute trực tiếp guest instruction theo cách tương tự.

Ngoài ra, native execution cũng có những engineering challenge riêng về memory mapping, exception handling, isolation và runtime compatibility.

Traditional emulator có thể linh hoạt hơn về target architecture và mức độ kiểm soát guest execution environment.

Nó không phải bài toán architecture mới thay thế hoàn toàn architecture cũ.

#### Q10. Native Execution có phải là Virtualization không?

Không hoàn toàn giống nhau.

Virtualization thường cung cấp một virtualized hardware environment để guest software, thường bao gồm cả guest OS, có thể hoạt động.

Native Execution theo hướng nxnative tập trung nhiều hơn vào việc cho guest application execute trực tiếp những instruction tương thích, đồng thời cung cấp system interface mà application cần.

Nó gần với application-level compatibility layer hơn là một full-system virtual machine.

#### Q11. nxnative khác gì Wine, Rosetta 2 và Proton?

|Technology|Bài toán chính|
|-|-|
|Wine|Windows application compatibility|
|Proton|Windows gaming compatibility trên Linux|
|Rosetta 2|x86-64 → ARM64 binary translation|
|nxnative|Switch application compatibility và ARM64 native execution|
|Traditional Switch Emulator|Reproduce Switch execution environment|

Điểm tương đồng là tất cả đều giải quyết một dạng compatibility problem.

Điểm khác nhau là scope của bài toán: CPU instruction, operating system interface, graphics API hoặc kết hợp nhiều layer.

#### Q12. Native Execution có thể đạt performance tương đương native port không?

Về lý thuyết, CPU execution overhead có thể giảm đáng kể nếu không cần instruction translation.

Nhưng performance của toàn bộ game còn phụ thuộc vào graphics translation, memory synchronization, OS services và rất nhiều yếu tố khác.

Một official native port còn có lợi thế là developer có original source code và có thể optimize trực tiếp cho target hardware.

Nên mình không assume rằng native execution sẽ luôn nhanh bằng native port. Cần benchmark cụ thể.

### 3. GPU & System Compatibility

#### Q13. CPU cùng ARM64 rồi thì bottleneck lớn nhất có phải là GPU không?

Có thể, nhưng không phải lúc nào cũng vậy.

Khi giảm được CPU translation overhead, graphics translation có thể trở thành bottleneck rõ ràng hơn.

Ngoài GPU rendering còn có shader compilation, synchronization, memory bandwidth và driver overhead.

Bottleneck thực sự phụ thuộc vào game, scene, host hardware và implementation.

Mình cần profiling data thay vì chỉ nhìn FPS để kết luận.

#### Q14. GPU Translation hoạt động như thế nào?

```text
              +-------------------------------+
              |     Nintendo Switch Game      |
              +---------------+---------------+
                              |
                              v
              +-------------------------------+
              |    Guest Graphics Commands    |
              +---------------+---------------+
                              |
                              v
  +-------------------------------------------------------+
  |                                                       |
  |              Graphics Translation Layer               |
  |                                                       |
  |  +---------------+ +---------------+ +---------------+ |
  |  |    Command    | |    Shader     | |   Resource    | |
  |  |  Translation  | |  Translation  | |    Mapping    | |
  |  +---------------+ +---------------+ +---------------+ |
  |                                                       |
  +---------------------------+---------------------------+
                              |
               +--------------+--------------+
               |                             |
               v                             v
       +---------------+             +---------------+
       |     Metal     |             |    Vulkan     |
       +-------+-------+             +-------+-------+
               |                             |
               v                             v
       +---------------+             +---------------+
       |   Apple GPU   |             |   Host GPU    |
       +---------------+             +---------------+
```

Game gửi graphics command với assumption rằng nó đang giao tiếp với graphics environment của Switch.

Translation layer cần convert những command, shader, texture, resource và pipeline state đó sang representation mà host graphics API hỗ trợ.

Đây không đơn giản là map một function call sang một function call khác, vì hai graphics architecture có thể có behavior và capability khác nhau.

#### Q15. Tại sao emulator hay bị shader compilation stutter?

Vì những shader và graphics pipeline mà game sử dụng có thể cần được translate và compile lại cho host GPU.

Khi game lần đầu sử dụng một shader hoặc pipeline chưa có trong cache, compilation có thể gây ra delay tại runtime.

Đó là lý do nhiều trường hợp lần đầu chơi bị stutter nhưng những lần tiếp theo lại smooth hơn.

Tuy nhiên không phải mọi stutter đều xuất phát từ shader compilation.

#### Q16. Tại sao cùng một game nhưng Snapdragon và Exynos lại có performance khác nhau?

Cùng ARM64 CPU architecture không có nghĩa là hai SoC có cùng GPU architecture, graphics driver, memory subsystem hoặc thermal behavior.

Compatibility của emulator còn phụ thuộc vào graphics driver và những optimization dành riêng cho hardware đó.

Trong personal case của mình, khó khăn lớn là documentation và community research dành cho Exynos mà mình tìm được ít hơn Snapdragon.

Nên mình phải tự experiment nhiều hơn thay vì chỉ follow existing configuration.

#### Q17. Tại sao một emulator chạy được game A nhưng không chạy được game B?

Vì mỗi game sử dụng những subset khác nhau của original platform functionality.

Game A có thể chỉ sử dụng những system service và GPU feature đã được implement.

Game B có thể phụ thuộc vào một behavior chưa được support, một synchronization mechanism khác hoặc một edge case chưa được xử lý.

Compatibility không phải là một binary state ở platform level. Nó thường phải được evaluate ở game level, thậm chí ở từng scene hoặc feature.

### 4. AI-assisted Reverse Engineering

Đây là phần nên chuẩn bị kỹ nhất về mặt phản biện, vì core message của video không chỉ là gaming hay emulator mà là việc AI giúp developer tiếp cận một technical domain mới.

#### Q18. Reverse Engineering bằng AI khác gì Reverse Engineering truyền thống?

```text
  +------------------------------------------------+
  |                    OBSERVE                     |
  |        Logs, crashes, runtime behavior         |
  +------------------------+-----------------------+
                           |
                           v
  +------------------------------------------------+
  |                    ANALYZE                     |
  |        Disassembly, registers, memory          |
  +------------------------+-----------------------+
                           |
                           v
  +------------------------------------------------+
  |                  HYPOTHESIZE                   |<-----+
  |              Possible root cause               |      |
  +------------------------+-----------------------+      |
                           |                              |
                           v                              |
  +------------------------------------------------+      |
  |                   IMPLEMENT                    |      |
  |                Proposed change                 |      |
  +------------------------+-----------------------+      |
                           |                              |
                           v                              |
  +------------------------------------------------+      |
  |                    VALIDATE                    |      |
  |           Tests, traces, benchmarks            |      |
  +------------------------+-----------------------+      |
                           |                              |
                           v                              |
                  +-----------------+                     |
                  |   Hypothesis    |                     |
                  |   Confirmed?    |                     |
                  +--------+--------+                     |
                           |                              |
                    +------+------+                       |
                    |             |                       |
                   YES            NO----------------------+
                    |
                    v
  +------------------------------------------------+
  |                    DOCUMENT                    |
  |          Reusable technical knowledge          |
  +------------------------------------------------+

              AI proposes. Evidence decides.
```

Fundamental workflow không thay đổi.

AI hỗ trợ investigation và implementation; validation vẫn phải dựa trên evidence.

Developer vẫn cần observe behavior, analyze evidence, đưa ra hypothesis, implement rồi validate.

Cái thay đổi là mình có thể delegate một phần research, analysis và implementation cho AI agent.

Thay vì tự đọc rất nhiều documentation, disassembly và source code để build mental model từ đầu, mình có thêm một công cụ hỗ trợ quá trình đó.

Nhưng correctness vẫn phải được xác nhận bằng actual execution behavior.

#### Q19. Làm sao AI có thể reverse engineer một thứ mà nó chưa từng được train?

AI không nhất thiết phải biết trước exact implementation của một binary.

Nó có thể sử dụng những context được cung cấp như machine code, disassembly, source code liên quan, register state, runtime log và documentation.

Từ những evidence đó, nó đưa ra hypothesis dựa trên kiến thức về computer architecture và programming pattern.

Nhưng hypothesis vẫn chỉ là hypothesis cho tới khi được validate.

AI không tự nhiên có ground truth về một undocumented system.

#### Q20. Nếu không có background về Compiler hay Reverse Engineering thì làm sao review code do AI generate?

Đây chính là limitation quan trọng.

AI có thể giảm entry barrier nhưng không loại bỏ nhu cầu hiểu fundamental concept.

Trong những domain như emulator development, mình vẫn cần hiểu ít nhất CPU architecture, memory, operating system và debugging methodology để đánh giá kết quả.

Mình nghĩ AI có thể giúp mình học những kiến thức đó trong quá trình giải quyết actual problem, thay vì phải master toàn bộ domain trước khi bắt đầu.

### 5. Personal Case Study – SwitchLibrary

#### Q21. SwitchLibrary thực chất là gì? Một emulator mới à?

Không. SwitchLibrary hiện tại là một private repository mình maintain cho personal use case.

Nó chủ yếu đóng vai trò như một engineering knowledge base, tổng hợp documentation, research, experiment, device-specific configuration và performance trade-off.

Mục tiêu là để những experiment sau có thể leverage knowledge từ experiment trước.

#### Q22. Optimize lên 30 FPS cụ thể là optimize những gì?

Trong use case của mình, mình research hardware constraint, thử những configuration khác nhau rồi chấp nhận trade-off về visual quality để đổi lấy performance.

Mục tiêu không phải là maximize benchmark score mà là đạt playable experience trên một device mình đã có sẵn.

Mỗi lần thử nghiệm thì mình document configuration và kết quả để những lần sau không phải bắt đầu lại từ đầu.

Preparation note: Nên mang theo actual configuration, emulator version, before/after benchmark và resolution để trả lời sâu hơn câu này.

#### Q23. 30 FPS có thực sự là một achievement không?

Nếu chỉ nhìn absolute performance thì 30 FPS không có gì quá đặc biệt.

Nhưng goal của experiment không phải là establish một world record về emulator performance.

Goal là xem một developer không chuyên về emulator development có thể sử dụng AI để research, understand và optimize một unfamiliar system tới mức usable hay không.

30 FPS chỉ là một measurable outcome của quá trình đó.

Value lớn hơn nằm ở knowledge mình tích lũy được.

### 6. Legal, Security & Limitations

#### Q24. Emulator và Reverse Engineering có hợp pháp không?

Mình nghĩ cần phân biệt emulator development, reverse engineering, copyright, game distribution và circumvention of protection mechanism.

Đây là những vấn đề khác nhau và còn phụ thuộc vào jurisdiction.

Việc một người sở hữu game không tự động có nghĩa là họ được phép thực hiện mọi hình thức modification hoặc bypass protection.

Scope của video này là technical exploration và educational discussion, không phải hướng dẫn phân phối game hay bypass protection.

#### Q25. Native Execution có security risk gì so với Emulation?

Guest binary vẫn là executable code.

Nếu execute trực tiếp trên host CPU, security phụ thuộc rất nhiều vào isolation mechanism, memory protection, privilege boundary và cách compatibility layer được implement.

Native execution không mặc định an toàn hơn hay nguy hiểm hơn mọi emulator. Cần xem actual architecture.

Với các project community còn experimental thì mình cũng không nên assume chúng có production-grade security.

#### Q26. AI có thể tạo ra code chạy được nhưng có memory corruption hoặc security vulnerability không?

Hoàn toàn có thể.

Một game launch thành công không có nghĩa là toàn bộ implementation đã correct.

Particularly với low-level programming, những bug liên quan đến memory, concurrency và synchronization có thể chỉ xuất hiện trong một số execution path nhất định.

Nên ngoài functional testing thì vẫn cần code review, regression testing và những validation mechanism phù hợp.

### 7. Future Direction & Broader Discussion

#### Q27. Những kiến thức này có application gì ngoài gaming?

Gaming chỉ là một use case khá thú vị để explore những fundamental concept có applicability rộng hơn.

|Concept|Application khác|
|-|-|
|Binary Translation|Cross-architecture software|
|Static Recompilation|Legacy software migration|
|Compatibility Layer|Cross-platform application|
|Reverse Engineering|Interoperability, debugging, security research|
|AI-assisted Debugging|Infrastructure và distributed systems|
|Knowledge Accumulation|Engineering documentation, maintenance|
|Runtime Analysis|Performance profiling, observability|

Đối với mình, value của hobby này không chỉ là chơi được game mà còn là có một actual problem để tìm hiểu những technology trước đây ít có cơ hội làm việc trực tiếp.

#### Q28. Biggest takeaway của toàn bộ experiment này là gì?

Trước đây, khi muốn explore một technical domain mới, mình phải invest khá nhiều thời gian để build đủ background knowledge trước khi có thể tạo ra một meaningful result.

Bây giờ AI có thể giúp mình rút ngắn feedback loop đó.

Mình có thể vừa learn, vừa implement, vừa experiment và continuously accumulate knowledge.

AI không chỉ giúp mình làm nhanh hơn những thứ mình đã biết cách làm.

Nó còn giúp mình tiếp cận những thứ mà trước đây mình chưa biết cách bắt đầu.

### 8. Tough questions – Những câu hỏi phản biện

Các câu này có thể được hỏi bởi audience có nhiều kinh nghiệm về System Engineering hoặc không quá optimistic về AI.

|Challenge|Key response|
|-|-|
|Native execution đâu có gì mới?|Đúng. Novelty mình muốn nói tới là accessibility và AI-assisted workflow.|
|Cái này chẳng phải Wine từ lâu đã làm rồi sao?|Similar compatibility concept, khác target platform và implementation scope.|
|AI chỉ tổng hợp documentation có sẵn?|Đó là một phần; phần khác là context-driven analysis và iterative investigation.|
|Chạy được game không chứng minh code đúng?|Đồng ý. Functional success không đồng nghĩa với correctness toàn diện.|
|Bạn có thực sự hiểu code AI generate không?|Mức độ hiểu biết phải được đánh giá qua ability to explain, debug và validate.|
|30 FPS thì mua Switch luôn cho nhanh?|Goal của mình là hobby, learning và tận dụng existing hardware.|
|Bạn có evidence AI nhanh hơn traditional workflow không?|Có personal observation, chưa có controlled productivity benchmark.|
|Repository Markdown thì có gì innovation?|Không claim innovation về storage; value nằm ở knowledge reuse.|
|Đây có phải một breakthrough về AI không?|Không nhất thiết. Đây là một practical application của existing AI capability.|
|Nếu AI sai ngay từ fundamental assumption thì sao?|Validate assumption dựa trên evidence và iterate khi hypothesis không đúng.|

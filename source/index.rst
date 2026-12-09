Godot: нулевой уровень
======================

.. container:: hero

   .. rst-class:: hero-lead

   Документация по движку Godot 4.7 и языку GDScript на русском языке. Каждый
   раздел сопровождается примерами, которые можно скачать и открыть в редакторе.
   Материал рассчитан на читателей без опыта программирования и работы с игровыми
   движками.

   .. container:: hero-actions

      .. link-button:: intro/install

         Начать с установки

      .. link-button:: gdscript/first_script
         :secondary:

         Первый скрипт

.. godot-demo:: showcase
   :title: Нулевой квартал
   :hint: WASD — ходьба и руль, мышь — прицел, ЛКМ — огонь, R — перезарядка, E — сесть в машину, пробел — ручник. Чтобы войти в метро, пройдите в оранжевый проём за перегородкой внутри здания.
   :touch-hint: Крестовина — ходьба и руль, Г — газ, О — огонь по направлению взгляда, С — сесть в машину, Р — ручник. Пустой магазин перезаряжается автоматически. Чтобы войти в метро, пройдите в оранжевый проём за перегородкой внутри здания.

.. rubric:: Общее
   :class: site-part

.. grid:: 1 1 2 2
   :gutter: 3

   .. grid-item-card:: 0. Знакомство с Godot
      :link: intro/index
      :link-type: doc
      :class-card: card-book

      Устройство движка, сравнение с Unity и Unreal Engine, язык GDScript,
      установка.

   .. grid-item-card:: 1. GDScript
      :link: gdscript/index
      :link-type: doc
      :class-card: card-code

      Синтаксис языка: переменные, типы, операторы, условия, циклы, функции,
      массивы, словари, строки, перечисления и классы.

   .. grid-item-card:: 2. Основы Godot
      :link: basics/index
      :link-type: doc
      :class-card: card-blocks

      Скрипт и узел, сцены, координаты, ввод, сигналы, отладка, анимация, звук,
      интерфейс, смена сцен и сохранение.

   .. grid-item-card:: Инструменты и ассеты
      :link: resources/index
      :link-type: doc
      :class-card: card-notes

      Чем рисовать спрайты, моделировать и делать звуки. Где брать бесплатные
      ассеты и как проверять их лицензии.

.. rubric:: 2D
   :class: site-part

.. grid:: 1 1 2 2
   :gutter: 3

   .. grid-item-card:: 3. Основы 2D
      :link: 2d/basics/index
      :link-type: doc
      :class-card: card-car

      Персонаж и физические тела, области, тайлы и шейдеры — узлы, из которых
      собирают 2D-игры.

   .. grid-item-card:: 4. Разработка простой игры
      :link: 2d/maze/index
      :link-type: doc
      :class-card: card-gamepad

      Аналог Pac-Man от замысла до экспорта: движение по клеткам, враги со
      своим характером, интерфейс.

   .. grid-item-card:: 5. Разработка игры посложнее
      :link: 2d/defense/index
      :link-type: doc
      :class-card: card-gamepad

      Tower defense по мотивам Kingdom Rush: волны врагов, три вида башен,
      деньги, звёзды за прохождение и выбор уровня.

   .. grid-item-card:: Рецепты 2D
      :link: 2d/recipes/index
      :link-type: doc
      :class-card: card-notes

      Справочник по движению, врагам, камере, атаке и строительству.
      Выбирайте рецепт под задачу своей игры.

.. rubric:: 3D
   :class: site-part

.. grid:: 1 1 2 2
   :gutter: 3

   .. grid-item-card:: 6. Основы 3D
      :link: 3d/basics/index
      :link-type: doc
      :class-card: card-joystick

      Пространство и Vector3, меши и материалы, камера и свет, уровни из CSG и
      GridMap, персонаж, физика, лучи, навигация, шейдеры, импорт моделей и
      анимация.

   .. grid-item-card:: 7. Разработка простой игры
      :link: 3d/grid/index
      :link-type: doc
      :class-card: card-gamepad

      GRID ZERO: расставляйте кабели на 3D-поле и подключите все здания,
      пока хватает деталей.

   .. grid-item-card:: 8. Разработка игры посложнее
      :link: 3d/dungeon/index
      :link-type: doc
      :class-card: card-gamepad

      Приключение по мотивам Breath of the Wild: оружие, которое ломается,
      щит, лук, лазание и параплан, лагерь врагов, подземелье и босс.

   .. grid-item-card:: Рецепты 3D
      :link: 3d/recipes/index
      :link-type: doc
      :class-card: card-notes

      Стили отрисовки, как в настоящих играх: мультяшный с травой и ветром,
      туман и глубина, силуэты, пиксельный 3D и первая PlayStation. Сглаживание,
      тени без лесенки, обработка кадра и эффекты: взрыв, молния, магия.

.. toctree::
   :hidden:
   :caption: Общее

   intro/index
   gdscript/index
   basics/index
   resources/index

.. toctree::
   :hidden:
   :caption: 2D

   2d/basics/index
   2d/maze/index
   2d/defense/index
   2d/recipes/index

.. toctree::
   :hidden:
   :caption: 3D

   3d/basics/index
   3d/grid/index
   3d/dungeon/index
   3d/recipes/index

.. toctree::
   :hidden:
   :caption: Справочник

   appendix/glossary
   appendix/trophies

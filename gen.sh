#!/bin/bash

################################################################################
#                   АВТОМАТИЧЕСКОЕ СОЗДАНИЕ ПРОЕКТА ДНЕВНИК                   #
#                        Для запуска из корня проекта                         #
#                                                                              #
#  Структура:                                                                 #
#  ~/AndroidStudioProjects/kotlin/max/KotlinPrac1Module5 ← вы здесь          #
#                                                                              #
#  Использование:                                                             #
#  cd ~/AndroidStudioProjects/kotlin/max/KotlinPrac1Module5                  #
#  bash create_diary_project.sh                                               #
#                                                                              #
################################################################################

# Получить абсолютный путь корневой папки проекта
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Установить переменную для пути к Java-файлам
JAVA_DIR="$PROJECT_ROOT/app/src/main/java/com/prac/kotlinprac1module5"

# Переименовать пакет с "diary" (используем существующий пакет)
PACKAGE_NAME="com.prac.kotlinprac1module5"
JAVA_PATH="${JAVA_DIR/kotlinprac1module5/diary}"

echo "════════════════════════════════════════════════════════════════════════════"
echo "📱 АВТОМАТИЧЕСКОЕ СОЗДАНИЕ ПРОЕКТА ДНЕВНИК"
echo "════════════════════════════════════════════════════════════════════════════"
echo ""
echo "📍 Корневая папка проекта: $PROJECT_ROOT"
echo "📍 Папка для файлов: $JAVA_DIR"
echo ""

################################################################################
#                   1. СОЗДАНИЕ СТРУКТУРЫ ДИРЕКТОРИЙ                          #
################################################################################

echo "🔨 ШАГ 1: Создание директорий..."

mkdir -p "$JAVA_DIR/presentation/screens"
mkdir -p "$JAVA_DIR/presentation/viewmodel"
mkdir -p "$JAVA_DIR/presentation/navigation"
mkdir -p "$JAVA_DIR/presentation/ui/theme"
mkdir -p "$JAVA_DIR/domain/model"
mkdir -p "$JAVA_DIR/domain/usecase"
mkdir -p "$JAVA_DIR/domain/repository"
mkdir -p "$JAVA_DIR/data/datasource"
mkdir -p "$JAVA_DIR/data/repository"
mkdir -p "$JAVA_DIR/di"

echo "✓ Директории созданы"
echo ""

################################################################################
#                   2. СОЗДАНИЕ ФАЙЛОВ DOMAIN LAYER                           #
################################################################################

echo "📝 ШАГ 2: Создание файлов Domain Layer..."

# DiaryEntry.kt
cat > "$JAVA_DIR/domain/model/DiaryEntry.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.domain.model

data class DiaryEntry(
    val id: String,
    val title: String,
    val content: String,
    val timestamp: Long,
    val fileName: String
)
EOF
echo "  ✓ DiaryEntry.kt"

# DiaryRepository.kt
cat > "$JAVA_DIR/domain/repository/DiaryRepository.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.domain.repository

import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry

interface DiaryRepository {
    suspend fun getAllEntries(): List<DiaryEntry>
    suspend fun saveEntry(entry: DiaryEntry)
    suspend fun deleteEntry(fileName: String)
    suspend fun getEntryByFileName(fileName: String): DiaryEntry?
}
EOF
echo "  ✓ DiaryRepository.kt"

# UseCases.kt
cat > "$JAVA_DIR/domain/usecase/UseCases.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.domain.usecase

import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry
import com.prac.kotlinprac1module5.diary.domain.repository.DiaryRepository

class GetAllEntriesUseCase(private val repository: DiaryRepository) {
    suspend operator fun invoke(): List<DiaryEntry> {
        return repository.getAllEntries()
    }
}

class SaveEntryUseCase(private val repository: DiaryRepository) {
    suspend operator fun invoke(entry: DiaryEntry) {
        repository.saveEntry(entry)
    }
}

class DeleteEntryUseCase(private val repository: DiaryRepository) {
    suspend operator fun invoke(fileName: String) {
        repository.deleteEntry(fileName)
    }
}

class GetEntryByFileNameUseCase(private val repository: DiaryRepository) {
    suspend operator fun invoke(fileName: String): DiaryEntry? {
        return repository.getEntryByFileName(fileName)
    }
}
EOF
echo "  ✓ UseCases.kt"

################################################################################
#                   3. СОЗДАНИЕ ФАЙЛОВ DATA LAYER                             #
################################################################################

echo "📝 ШАГ 3: Создание файлов Data Layer..."

# LocalDiaryDataSource.kt
cat > "$JAVA_DIR/data/datasource/LocalDiaryDataSource.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.data.datasource

import android.content.Context
import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry
import java.io.File

class LocalDiaryDataSource(private val context: Context) {

    private val diaryDir: File
        get() = context.filesDir

    fun getAllEntries(): List<DiaryEntry> {
        val files = diaryDir.listFiles() ?: return emptyList()

        return files
            .filter { it.isFile && it.name.endsWith(".txt") }
            .map { file ->
                val content = file.readText()
                val parts = parseFileName(file.name)

                DiaryEntry(
                    id = parts.first,
                    title = parts.second,
                    content = content,
                    timestamp = parts.first.toLongOrNull() ?: 0L,
                    fileName = file.name
                )
            }
            .sortedByDescending { it.timestamp }
    }

    fun saveEntry(fileName: String, content: String) {
        val file = File(diaryDir, fileName)
        file.writeText(content)
    }

    fun deleteEntry(fileName: String) {
        val file = File(diaryDir, fileName)
        if (file.exists()) {
            file.delete()
        }
    }

    fun getEntryContent(fileName: String): String? {
        val file = File(diaryDir, fileName)
        return if (file.exists()) file.readText() else null
    }

    private fun parseFileName(fileName: String): Pair<String, String> {
        val nameWithoutExt = fileName.removeSuffix(".txt")
        val parts = nameWithoutExt.split("_", limit = 2)

        return if (parts.size == 2) {
            Pair(parts[0], parts[1])
        } else {
            Pair(parts[0], "")
        }
    }
}
EOF
echo "  ✓ LocalDiaryDataSource.kt"

# DiaryRepositoryImpl.kt
cat > "$JAVA_DIR/data/repository/DiaryRepositoryImpl.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.data.repository

import com.prac.kotlinprac1module5.diary.data.datasource.LocalDiaryDataSource
import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry
import com.prac.kotlinprac1module5.diary.domain.repository.DiaryRepository

class DiaryRepositoryImpl(
    private val localDataSource: LocalDiaryDataSource
) : DiaryRepository {

    override suspend fun getAllEntries(): List<DiaryEntry> {
        return localDataSource.getAllEntries()
    }

    override suspend fun saveEntry(entry: DiaryEntry) {
        localDataSource.saveEntry(entry.fileName, entry.content)
    }

    override suspend fun deleteEntry(fileName: String) {
        localDataSource.deleteEntry(fileName)
    }

    override suspend fun getEntryByFileName(fileName: String): DiaryEntry? {
        val content = localDataSource.getEntryContent(fileName) ?: return null
        val parts = parseFileName(fileName)

        return DiaryEntry(
            id = parts.first,
            title = parts.second,
            content = content,
            timestamp = parts.first.toLongOrNull() ?: 0L,
            fileName = fileName
        )
    }

    private fun parseFileName(fileName: String): Pair<String, String> {
        val nameWithoutExt = fileName.removeSuffix(".txt")
        val parts = nameWithoutExt.split("_", limit = 2)

        return if (parts.size == 2) {
            Pair(parts[0], parts[1])
        } else {
            Pair(parts[0], "")
        }
    }
}
EOF
echo "  ✓ DiaryRepositoryImpl.kt"

################################################################################
#                   4. СОЗДАНИЕ ФАЙЛОВ PRESENTATION LAYER                     #
################################################################################

echo "📝 ШАГ 4: Создание файлов Presentation Layer..."

# DiaryScreen.kt
cat > "$JAVA_DIR/presentation/navigation/DiaryScreen.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.presentation.navigation

sealed class DiaryScreen {
    data object List : DiaryScreen()
    data class Edit(val fileName: String? = null) : DiaryScreen()
}
EOF
echo "  ✓ DiaryScreen.kt"

# DiaryViewModels.kt
cat > "$JAVA_DIR/presentation/viewmodel/DiaryViewModels.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.presentation.viewmodel

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry
import com.prac.kotlinprac1module5.diary.domain.usecase.*
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch
import java.text.SimpleDateFormat
import java.util.*

data class DiaryListState(
    val entries: List<DiaryEntry> = emptyList(),
    val isLoading: Boolean = false,
    val error: String? = null
)

class DiaryListViewModel(
    private val getAllEntriesUseCase: GetAllEntriesUseCase,
    private val deleteEntryUseCase: DeleteEntryUseCase
) : ViewModel() {

    private val _state = MutableStateFlow(DiaryListState())
    val state: StateFlow<DiaryListState> = _state

    init {
        loadEntries()
    }

    private fun loadEntries() {
        viewModelScope.launch {
            try {
                _state.value = _state.value.copy(isLoading = true)
                val entries = getAllEntriesUseCase()
                _state.value = _state.value.copy(
                    entries = entries,
                    isLoading = false,
                    error = null
                )
            } catch (e: Exception) {
                _state.value = _state.value.copy(
                    isLoading = false,
                    error = e.message
                )
            }
        }
    }

    fun deleteEntry(fileName: String) {
        viewModelScope.launch {
            try {
                deleteEntryUseCase(fileName)
                val newEntries = _state.value.entries.filter { it.fileName != fileName }
                _state.value = _state.value.copy(entries = newEntries)
            } catch (e: Exception) {
                _state.value = _state.value.copy(error = e.message)
            }
        }
    }

    fun addEntryToList(entry: DiaryEntry) {
        val newEntries = listOf(entry) + _state.value.entries
        _state.value = _state.value.copy(entries = newEntries)
    }

    fun getPreview(entry: DiaryEntry): String {
        val preview = entry.content.take(40).replace("\n", " ")
        return if (entry.content.length > 40) "$preview..." else preview
    }

    fun formatDate(timestamp: Long): String {
        val sdf = SimpleDateFormat("dd.MM.yyyy HH:mm", Locale("ru", "RU"))
        return sdf.format(Date(timestamp))
    }
}

data class DiaryEditState(
    val title: String = "",
    val content: String = "",
    val isLoading: Boolean = false,
    val error: String? = null,
    val isSaved: Boolean = false
)

class DiaryEditViewModel(
    private val saveEntryUseCase: SaveEntryUseCase,
    private val getEntryByFileNameUseCase: GetEntryByFileNameUseCase
) : ViewModel() {

    private val _state = MutableStateFlow(DiaryEditState())
    val state: StateFlow<DiaryEditState> = _state

    private var currentFileName: String? = null
    private val dateFormat = SimpleDateFormat("yyyy-MM-dd_HH-mm-ss", Locale.US)

    fun loadEntry(fileName: String) {
        viewModelScope.launch {
            try {
                currentFileName = fileName
                val entry = getEntryByFileNameUseCase(fileName)
                if (entry != null) {
                    _state.value = _state.value.copy(
                        title = entry.title,
                        content = entry.content
                    )
                }
            } catch (e: Exception) {
                _state.value = _state.value.copy(error = e.message)
            }
        }
    }

    fun setTitle(title: String) {
        _state.value = _state.value.copy(title = title)
    }

    fun setContent(content: String) {
        _state.value = _state.value.copy(content = content)
    }

    fun saveEntry(): Pair<DiaryEntry?, Long?> {
        val title = _state.value.title
        val content = _state.value.content

        if (content.isBlank()) {
            _state.value = _state.value.copy(error = "Запись не может быть пустой")
            return Pair(null, null)
        }

        val timestamp = System.currentTimeMillis()
        val fileName = if (title.isNotBlank()) {
            "${dateFormat.format(Date(timestamp))}_${title.take(20)}.txt"
        } else {
            "${dateFormat.format(Date(timestamp))}.txt"
        }

        viewModelScope.launch {
            try {
                val entry = DiaryEntry(
                    id = timestamp.toString(),
                    title = title,
                    content = content,
                    timestamp = timestamp,
                    fileName = fileName
                )
                saveEntryUseCase(entry)
                _state.value = _state.value.copy(
                    isSaved = true,
                    error = null
                )
            } catch (e: Exception) {
                _state.value = _state.value.copy(error = e.message)
            }
        }

        return Pair(
            DiaryEntry(
                id = timestamp.toString(),
                title = title,
                content = content,
                timestamp = timestamp,
                fileName = fileName
            ),
            timestamp
        )
    }

    fun resetState() {
        _state.value = DiaryEditState()
        currentFileName = null
    }
}
EOF
echo "  ✓ DiaryViewModels.kt"

# DiaryListScreen.kt
cat > "$JAVA_DIR/presentation/screens/DiaryListScreen.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.presentation.screens

import androidx.compose.foundation.ExperimentalFoundationApi
import androidx.compose.foundation.background
import androidx.compose.foundation.combinedClickable
import androidx.compose.foundation.layout.*
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.prac.kotlinprac1module5.diary.domain.model.DiaryEntry
import com.prac.kotlinprac1module5.diary.presentation.viewmodel.DiaryListViewModel

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun DiaryListScreen(
    viewModel: DiaryListViewModel,
    onCreateNew: () -> Unit,
    onEditEntry: (String) -> Unit
) {
    val state by viewModel.state.collectAsState()
    var selectedEntry: DiaryEntry? by remember { mutableStateOf(null) }
    var showDeleteDialog by remember { mutableStateOf(false) }

    Scaffold(
        floatingActionButton = {
            FloatingActionButton(
                onClick = onCreateNew,
                containerColor = MaterialTheme.colorScheme.primary,
                modifier = Modifier.size(56.dp)
            ) {
                Icon(
                    imageVector = Icons.Default.Add,
                    contentDescription = "Новая запись",
                    tint = MaterialTheme.colorScheme.onPrimary,
                    modifier = Modifier.size(28.dp)
                )
            }
        }
    ) { innerPadding ->
        Box(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .background(MaterialTheme.colorScheme.background)
        ) {
            when {
                state.isLoading -> {
                    CircularProgressIndicator(
                        modifier = Modifier.align(Alignment.Center)
                    )
                }
                state.entries.isEmpty() -> {
                    EmptyStateScreen()
                }
                else -> {
                    LazyColumn(
                        modifier = Modifier
                            .fillMaxSize()
                            .padding(horizontal = 8.dp),
                        contentPadding = PaddingValues(vertical = 8.dp),
                        verticalArrangement = Arrangement.spacedBy(8.dp)
                    ) {
                        items(
                            items = state.entries,
                            key = { it.fileName }
                        ) { entry ->
                            DiaryEntryCard(
                                entry = entry,
                                preview = viewModel.getPreview(entry),
                                formattedDate = viewModel.formatDate(entry.timestamp),
                                onClick = { onEditEntry(entry.fileName) },
                                onLongClick = {
                                    selectedEntry = entry
                                    showDeleteDialog = true
                                }
                            )
                        }
                    }
                }
            }

            if (state.error != null) {
                ErrorSnackBar(
                    message = state.error ?: "Неизвестная ошибка",
                    modifier = Modifier.align(Alignment.BottomCenter)
                )
            }
        }
    }

    if (showDeleteDialog && selectedEntry != null) {
        DeleteConfirmDialog(
            title = selectedEntry!!.title.ifBlank { "Без названия" },
            onConfirm = {
                viewModel.deleteEntry(selectedEntry!!.fileName)
                showDeleteDialog = false
                selectedEntry = null
            },
            onDismiss = {
                showDeleteDialog = false
                selectedEntry = null
            }
        )
    }
}

@OptIn(ExperimentalFoundationApi::class)
@Composable
fun DiaryEntryCard(
    entry: DiaryEntry,
    preview: String,
    formattedDate: String,
    onClick: () -> Unit,
    onLongClick: () -> Unit
) {
    Card(
        modifier = Modifier
            .fillMaxWidth()
            .combinedClickable(
                onClick = onClick,
                onLongClick = onLongClick
            )
            .padding(4.dp),
        elevation = CardDefaults.cardElevation(defaultElevation = 2.dp),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.surface
        )
    ) {
        Column(
            modifier = Modifier
                .fillMaxWidth()
                .padding(12.dp),
            verticalArrangement = Arrangement.spacedBy(6.dp)
        ) {
            if (entry.title.isNotBlank()) {
                Text(
                    text = entry.title,
                    fontSize = 16.sp,
                    fontWeight = FontWeight.Bold,
                    color = MaterialTheme.colorScheme.onSurface
                )
            }

            Text(
                text = preview,
                fontSize = 14.sp,
                color = MaterialTheme.colorScheme.onSurfaceVariant,
                maxLines = 2
            )

            Text(
                text = formattedDate,
                fontSize = 12.sp,
                color = MaterialTheme.colorScheme.outline
            )
        }
    }
}

@Composable
fun EmptyStateScreen() {
    Column(
        modifier = Modifier
            .fillMaxSize()
            .padding(16.dp),
        horizontalAlignment = Alignment.CenterHorizontally,
        verticalArrangement = Arrangement.Center
    ) {
        Text(
            text = "У вас пока нет записей",
            fontSize = 20.sp,
            fontWeight = FontWeight.Bold,
            color = MaterialTheme.colorScheme.onBackground
        )

        Spacer(modifier = Modifier.height(8.dp))

        Text(
            text = "Нажмите +, чтобы создать первую запись",
            fontSize = 14.sp,
            color = MaterialTheme.colorScheme.onBackgroundVariant
        )
    }
}

@Composable
fun DeleteConfirmDialog(
    title: String,
    onConfirm: () -> Unit,
    onDismiss: () -> Unit
) {
    AlertDialog(
        onDismissRequest = onDismiss,
        title = { Text("Удалить запись?") },
        text = { Text("Вы уверены, что хотите удалить запись «$title»?") },
        confirmButton = {
            Button(
                onClick = onConfirm,
                colors = ButtonDefaults.buttonColors(
                    containerColor = MaterialTheme.colorScheme.error
                )
            ) {
                Icon(
                    imageVector = Icons.Default.Delete,
                    contentDescription = null,
                    modifier = Modifier.size(16.dp)
                )
                Spacer(modifier = Modifier.width(4.dp))
                Text("Удалить")
            }
        },
        dismissButton = {
            TextButton(onClick = onDismiss) {
                Text("Отмена")
            }
        }
    )
}

@Composable
fun ErrorSnackBar(message: String, modifier: Modifier = Modifier) {
    Card(
        modifier = modifier
            .padding(16.dp)
            .fillMaxWidth(),
        colors = CardDefaults.cardColors(
            containerColor = MaterialTheme.colorScheme.error
        )
    ) {
        Text(
            text = message,
            color = MaterialTheme.colorScheme.onError,
            modifier = Modifier.padding(12.dp),
            fontSize = 14.sp
        )
    }
}
EOF
echo "  ✓ DiaryListScreen.kt"

# DiaryEditScreen.kt
cat > "$JAVA_DIR/presentation/screens/DiaryEditScreen.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.presentation.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.*
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.ArrowBack
import androidx.compose.material.icons.filled.Check
import androidx.compose.material3.*
import androidx.compose.runtime.*
import androidx.compose.ui.Modifier
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.sp
import com.prac.kotlinprac1module5.diary.presentation.viewmodel.DiaryEditViewModel

@Composable
fun DiaryEditScreen(
    viewModel: DiaryEditViewModel,
    fileName: String?,
    onBack: () -> Unit,
    onSave: () -> Unit
) {
    val state by viewModel.state.collectAsState()

    LaunchedEffect(fileName) {
        if (fileName != null) {
            viewModel.loadEntry(fileName)
        } else {
            viewModel.resetState()
        }
    }

    LaunchedEffect(state.isSaved) {
        if (state.isSaved) {
            onSave()
            viewModel.resetState()
        }
    }

    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text("Запись в дневник") },
                navigationIcon = {
                    IconButton(onClick = onBack) {
                        Icon(
                            imageVector = Icons.Default.ArrowBack,
                            contentDescription = "Назад"
                        )
                    }
                },
                colors = TopAppBarDefaults.topAppBarColors(
                    containerColor = MaterialTheme.colorScheme.primary,
                    titleContentColor = MaterialTheme.colorScheme.onPrimary,
                    navigationIconContentColor = MaterialTheme.colorScheme.onPrimary
                )
            )
        }
    ) { innerPadding ->
        Column(
            modifier = Modifier
                .fillMaxSize()
                .padding(innerPadding)
                .background(MaterialTheme.colorScheme.background)
                .padding(16.dp),
            verticalArrangement = Arrangement.SpaceBetween
        ) {
            Column(
                modifier = Modifier
                    .weight(1f)
                    .fillMaxWidth(),
                verticalArrangement = Arrangement.spacedBy(12.dp)
            ) {
                OutlinedTextField(
                    value = state.title,
                    onValueChange = { viewModel.setTitle(it) },
                    label = { Text("Заголовок (опционально)") },
                    modifier = Modifier.fillMaxWidth(),
                    singleLine = true,
                    textStyle = MaterialTheme.typography.bodyMedium.copy(
                        fontSize = 16.sp,
                        fontWeight = FontWeight.SemiBold
                    ),
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedBorderColor = MaterialTheme.colorScheme.primary,
                        unfocusedBorderColor = MaterialTheme.colorScheme.outline
                    )
                )

                OutlinedTextField(
                    value = state.content,
                    onValueChange = { viewModel.setContent(it) },
                    label = { Text("Текст записи") },
                    modifier = Modifier
                        .fillMaxWidth()
                        .weight(1f),
                    minLines = 8,
                    colors = OutlinedTextFieldDefaults.colors(
                        focusedBorderColor = MaterialTheme.colorScheme.primary,
                        unfocusedBorderColor = MaterialTheme.colorScheme.outline
                    ),
                    textStyle = MaterialTheme.typography.bodyMedium.copy(fontSize = 14.sp)
                )
            }

            if (state.error != null) {
                Card(
                    modifier = Modifier
                        .fillMaxWidth()
                        .padding(bottom = 8.dp),
                    colors = CardDefaults.cardColors(
                        containerColor = MaterialTheme.colorScheme.error
                    )
                ) {
                    Text(
                        text = state.error ?: "Ошибка",
                        color = MaterialTheme.colorScheme.onError,
                        modifier = Modifier.padding(12.dp),
                        fontSize = 12.sp
                    )
                }
            }

            Row(
                modifier = Modifier
                    .fillMaxWidth()
                    .padding(top = 8.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp)
            ) {
                OutlinedButton(
                    onClick = onBack,
                    modifier = Modifier
                        .weight(1f)
                        .height(48.dp)
                ) {
                    Text("Отмена")
                }

                Button(
                    onClick = {
                        val (entry, _) = viewModel.saveEntry()
                        if (entry != null) {
                            onSave()
                        }
                    },
                    modifier = Modifier
                        .weight(1f)
                        .height(48.dp),
                    colors = ButtonDefaults.buttonColors(
                        containerColor = MaterialTheme.colorScheme.primary
                    )
                ) {
                    Icon(
                        imageVector = Icons.Default.Check,
                        contentDescription = null,
                        modifier = Modifier.size(16.dp)
                    )
                    Spacer(modifier = Modifier.width(4.dp))
                    Text("Сохранить")
                }
            }
        }
    }
}
EOF
echo "  ✓ DiaryEditScreen.kt"

# DiaryTheme.kt
cat > "$JAVA_DIR/presentation/ui/theme/DiaryTheme.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.presentation.ui.theme

import androidx.compose.foundation.isSystemInDarkMode
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color

private val DarkColorScheme = darkColorScheme(
    primary = Color(0xFF6C5CE7),
    onPrimary = Color(0xFFFFFFFF),
    primaryContainer = Color(0xFF5F4FD2),
    onPrimaryContainer = Color(0xFFF0EDFF),
    secondary = Color(0xFF74A4C9),
    onSecondary = Color(0xFFFFFFFF),
    background = Color(0xFF1A1A1A),
    onBackground = Color(0xFFE0E0E0),
    surface = Color(0xFF2D2D2D),
    onSurface = Color(0xFFE0E0E0),
    outline = Color(0xFF909090)
)

private val LightColorScheme = lightColorScheme(
    primary = Color(0xFF6C5CE7),
    onPrimary = Color(0xFFFFFFFF),
    primaryContainer = Color(0xFFECE6FF),
    onPrimaryContainer = Color(0xFF230062),
    secondary = Color(0xFF74A4C9),
    onSecondary = Color(0xFFFFFFFF),
    background = Color(0xFFFAFBFC),
    onBackground = Color(0xFF1A1A1A),
    surface = Color(0xFFFFFFFF),
    onSurface = Color(0xFF1A1A1A),
    outline = Color(0xFF79747E)
)

@Composable
fun DiaryTheme(
    darkTheme: Boolean = isSystemInDarkMode(),
    content: @Composable () -> Unit
) {
    val colorScheme = when {
        darkTheme -> DarkColorScheme
        else -> LightColorScheme
    }

    MaterialTheme(
        colorScheme = colorScheme,
        content = content
    )
}
EOF
echo "  ✓ DiaryTheme.kt"

# DiaryContainer.kt (DI)
echo "📝 ШАГ 5: Создание файла DI Layer..."

cat > "$JAVA_DIR/di/DiaryContainer.kt" << 'EOF'
package com.prac.kotlinprac1module5.diary.di

import android.content.Context
import com.prac.kotlinprac1module5.diary.data.datasource.LocalDiaryDataSource
import com.prac.kotlinprac1module5.diary.data.repository.DiaryRepositoryImpl
import com.prac.kotlinprac1module5.diary.domain.repository.DiaryRepository
import com.prac.kotlinprac1module5.diary.domain.usecase.*
import com.prac.kotlinprac1module5.diary.presentation.viewmodel.DiaryEditViewModel
import com.prac.kotlinprac1module5.diary.presentation.viewmodel.DiaryListViewModel

object DiaryContainer {

    fun provideDiaryListViewModel(context: Context): DiaryListViewModel {
        val localDataSource = LocalDiaryDataSource(context)
        val repository: DiaryRepository = DiaryRepositoryImpl(localDataSource)

        val getAllEntriesUseCase = GetAllEntriesUseCase(repository)
        val deleteEntryUseCase = DeleteEntryUseCase(repository)

        return DiaryListViewModel(getAllEntriesUseCase, deleteEntryUseCase)
    }

    fun provideDiaryEditViewModel(context: Context): DiaryEditViewModel {
        val localDataSource = LocalDiaryDataSource(context)
        val repository: DiaryRepository = DiaryRepositoryImpl(localDataSource)

        val saveEntryUseCase = SaveEntryUseCase(repository)
        val getEntryByFileNameUseCase = GetEntryByFileNameUseCase(repository)

        return DiaryEditViewModel(saveEntryUseCase, getEntryByFileNameUseCase)
    }
}
EOF
echo "  ✓ DiaryContainer.kt"

################################################################################
#                       ПРОВЕРКА И ИТОГОВЫЙ РЕЗУЛЬТАТ                         #
################################################################################

echo ""
echo "════════════════════════════════════════════════════════════════════════════"
echo "✅ ПРОЕКТ УСПЕШНО СОЗДАН!"
echo "════════════════════════════════════════════════════════════════════════════"
echo ""

# Показать структуру созданных файлов
echo "📂 Созданная структура папок:"
echo ""
find "$JAVA_DIR" -type f -name "*.kt" | sed "s|$JAVA_DIR/||" | sort | while read file; do
    echo "   ✓ $file"
done

echo ""
echo "════════════════════════════════════════════════════════════════════════════"
echo "📋 СЛЕДУЮЩИЕ ШАГИ:"
echo "════════════════════════════════════════════════════════════════════════════"
echo ""
echo "1️⃣  Откройте проект в Android Studio"
echo ""
echo "2️⃣  Обновите файл: app/build.gradle.kts"
echo "    (скопируйте зависимости из НЕОБХОДИМЫЕ_ИЗМЕНЕНИЯ.txt)"
echo ""
echo "3️⃣  Обновите файл: app/src/main/AndroidManifest.xml"
echo "    (скопируйте конфиг из НЕОБХОДИМЫЕ_ИЗМЕНЕНИЯ.txt)"
echo ""
echo "4️⃣  Создайте/обновите: app/src/main/res/values/strings.xml"
echo "    (скопируйте из НЕОБХОДИМЫЕ_ИЗМЕНЕНИЯ.txt)"
echo ""
echo "5️⃣  В Android Studio выполните: File → Sync Now"
echo ""
echo "6️⃣  Замените содержимое MainActivity.kt на код из ДОКУМЕНТАЦИЯ.txt"
echo ""
echo "7️⃣  Запустите приложение: Shift+F10"
echo ""
echo "════════════════════════════════════════════════════════════════════════════"
echo "🎉 Готово! Все 11 файлов Kotlin созданы!"
echo "════════════════════════════════════════════════════════════════════════════"
echo ""
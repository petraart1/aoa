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

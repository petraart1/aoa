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

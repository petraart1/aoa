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

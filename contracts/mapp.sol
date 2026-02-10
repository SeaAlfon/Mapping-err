// SPDX-License-Identifier: MIT
pragma solidity ^0.8.17;

contract FavoriteRecords {
    // Маппинг для проверки, одобрен ли альбом
    mapping(string => bool) private approvedRecords;
    // Массив для хранения списка всех одобренных альбомов
    string[] private approvedRecordsIndex;

    // Маппинг для хранения избранного конкретного пользователя
    mapping(address => mapping(string => bool)) public userFavorites;
    // Маппинг для хранения списка избранных альбомов пользователя (для итерации)
    mapping(address => string[]) private userFavoritesIndex;

    // Кастомная ошибка
    error NotApproved(string albumName);

    constructor() {
        // Инициализация списка одобренных альбомов
        approvedRecordsIndex = [
            "Thriller",
            "Back in Black",
            "The Bodyguard",
            "The Dark Side of the Moon",
            "Their Greatest Hits (1971-1975)",
            "Hotel California",
            "Come On Over",
            "Rumours",
            "Saturday Night Fever"
        ];

        // Заполнение маппинга для быстрого поиска
        for (uint i = 0; i < approvedRecordsIndex.length; i++) {
            approvedRecords[approvedRecordsIndex[i]] = true;
        }
    }

    // Возвращает список всех доступных альбомов
    function getApprovedRecords() public view returns (string[] memory) {
        return approvedRecordsIndex;
    }

    // Добавляет альбом в избранное
    // Используем 'calldata' вместо 'memory' для экономии газа
    function addRecord(string calldata _albumName) public {
        // Проверяем, есть ли альбом в списке одобренных
        if (!approvedRecords[_albumName]) {
            // Исправлен синтаксис вызова ошибки
            revert NotApproved(_albumName);
        }

        // Проверяем, не добавлен ли уже этот альбом
        if (!userFavorites[msg.sender][_albumName]) {
            userFavorites[msg.sender][_albumName] = true;
            userFavoritesIndex[msg.sender].push(_albumName);
        }
    }

    // Возвращает список избранных альбомов конкретного пользователя
    function getUserFavorites(address _address) public view returns (string[] memory) {
        return userFavoritesIndex[_address];
    }

    // Сбрасывает список избранного вызывающего пользователя
    function resetUserFavorites() public {
        // Получаем длину массива один раз для экономии газа в цикле
        uint length = userFavoritesIndex[msg.sender].length;
        
        for (uint i = 0; i < length; i++) {
            string memory record = userFavoritesIndex[msg.sender][i];
            // Удаляем запись из маппинга (ставим false)
            delete userFavorites[msg.sender][record];
        }
        
        // Удаляем сам массив индексов
        delete userFavoritesIndex[msg.sender];
    }
}
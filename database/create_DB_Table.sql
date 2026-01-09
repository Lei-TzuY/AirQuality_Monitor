CREATE DATABASE IF NOT EXISTS `aiot_air` DEFAULT CHARACTER SET utf8 COLLATE utf8_general_ci;
USE `aiot_air`;


CREATE TABLE IF NOT EXISTS `history` (
  `id` int(11) NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `temperature` double NOT NULL,
  `humidity` double NOT NULL,
  `tvoc` int(11) NOT NULL,
  `co2` int(11) NOT NULL,
  `pm25` int(11) NOT NULL,
  `hcho` double NOT NULL,
  `timestamp` int(11) NOT NULL,
  `datetime` datetime NOT NULL
) ENGINE=InnoDB AUTO_INCREMENT=1 DEFAULT CHARSET=utf8;
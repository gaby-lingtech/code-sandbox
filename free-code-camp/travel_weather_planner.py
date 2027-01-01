1: distance_mi = 5
2: is_raining = False
3: has_bike = True
4: has_car = False
5: has_ride_share_app = True
6:
7: if not distance_mi:
8:     print(False)
9: elif distance_mi <= 1:
10:     print(not is_raining)
11: elif distance_mi <= 6:
12:     print(has_bike and not is_raining)
13: else:
14:     print(has_car or has_ride_share_app)

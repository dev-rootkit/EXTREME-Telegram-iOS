import PeerInfoCommon
import UIKit
import UserNotifications

enum ExtremeHub {
    static let notificationID = "com.devrootkit.extreme.local-notice.v1"
    private static let clipboardSetting = "EXTREME.expiringClipboard"
    static let logo = "/9j/4AAQSkZJRgABAQAAAQABAAD/4gHYSUNDX1BST0ZJTEUAAQEAAAHIAAAAAAQwAABtbnRyUkdCIFhZWiAH4AABAAEAAAAAAABhY3NwAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAQAA9tYAAQAAAADTLQAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAlkZXNjAAAA8AAAACRyWFlaAAABFAAAABRnWFlaAAABKAAAABRiWFlaAAABPAAAABR3dHB0AAABUAAAABRyVFJDAAABZAAAAChnVFJDAAABZAAAAChiVFJDAAABZAAAAChjcHJ0AAABjAAAADxtbHVjAAAAAAAAAAEAAAAMZW5VUwAAAAgAAAAcAHMAUgBHAEJYWVogAAAAAAAAb6IAADj1AAADkFhZWiAAAAAAAABimQAAt4UAABjaWFlaIAAAAAAAACSgAAAPhAAAts9YWVogAAAAAAAA9tYAAQAAAADTLXBhcmEAAAAAAAQAAAACZmYAAPKnAAANWQAAE9AAAApbAAAAAAAAAABtbHVjAAAAAAAAAAEAAAAMZW5VUwAAACAAAAAcAEcAbwBvAGcAbABlACAASQBuAGMALgAgADIAMAAxADb/2wBDAAUDBAQEAwUEBAQFBQUGBwwIBwcHBw8LCwkMEQ8SEhEPERETFhwXExQaFRERGCEYGh0dHx8fExciJCIeJBweHx7/2wBDAQUFBQcGBw4ICA4eFBEUHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh4eHh7/wAARCAEWAYYDAREAAhEBAxEB/8QAHQAAAgEFAQEAAAAAAAAAAAAAAAECAwQFBgcICf/EAF4QAAEDAwIDBQMHBgYJEAsAAAEAAgMEBREGIQcSMRNBUWFxCCIyFBVCUoGRsSNicqGy0hYXM5XB0SQ2Q3OUorPT8AklJzQ1RFRWY2RlgoWSo/EmRUZTdHWDhKTC4v/EABsBAQEBAQEBAQEAAAAAAAAAAAABAgMEBQYH/8QANREAAgIBBAEDAgQEBQUBAAAAAAECEQMEEiExBRMiQQZRMmFxgSMzNJEUJEKhsVLB0eHwcv/aAAwDAQACEQMRAD8A8msX0UaRPKpQyqBg7qoEm96tgmHiGF056t2YPFx/q6rpXt3Axp3cXErxt2SxeKgI96gBCAgBCghLBCjHRACAMKgm0bKgeFUgMAZVoDwlAkGrSQSG1u6qiUkGLagA5CmwCLNu5NgEWlZcaAiMLFGaIHKlFIkFZAsbICKyBFAGEMkgFkpE+SpCKAEAIAQAgBACAY6IBoAVLQx0QDCFJKgrtO66AfN5K2LJDorZQHVUFWNpcQ0dSrFNsFtXTNfL2cf8nHsPM95XPJk5pAt8khcrM0JChhSyCSyAlgEsB3JYSBU0MdEABASAWkCQVSA2glaSBNrfJWhRMN8lpRLRMMW1EpNrMldEhRIRrpsFEhCT3K+izaQGFwzkEKek6sztZSdGubg0EiDmbLDRllFzeoXNolEMLFChHwWaIJSiiwlAMKUCOVkyIoBIAQAgBACAAgHhAPGyFoeNlUKABGrKSDfNVIDDcKpAYGQjQKoWwNASHRaKMIgSqJOwp8D+Vk282jxXVzUFQLDqvC+yAUQFlaMtiyVkWGSqVBkoKG3dQUPuRAS0UbUBILSQGMKpAmxq0kEVGtWkrLRUDdl0UATDfJdVE3RUYzwXSMBTLiGAnfH6l1WKypFzS0M9TPHT01PLPNK7ljjjYXPefAAbleqGkclZtQZ3vhp7PMz6eO7cQap9tg+Ntsp3g1Ug8Hu6RDy3Pom6P4MSt/f4/wDZ2jjZmuIvBXSd4pzPo9vzBXMaA2mkkdJTT4GNycuY8+O4J6heqOGdVk5/5Oy07kjzpqnTd305dZLbeKGSkqG7gO3a9v1mu6OHmF48uma6PJPG4OjCvjwCvFLC0cmig5i4yiZKL24XJxIUiAsEoWyzQAYUYE4bLIILJkRQCQAgBACAEAwgJdyiNJAOi0kB9yAMLSQJDogJBVAk0DdUEgiA1QSHRaKVIw0NdLIcMZ18/RajS5YLGoldNKZH9T+C4ZJbnZmRSXMgKgEAIAQAgJN6KFDKqRQCoJtGyqA91pIE2DZbSBVYzJW1EqRVazZdIxotFWNme5dIxNFdkR64XeEGbii4hpyQTjYDJXrx6dyNxjZ1jhTwS1PrGKO41LfmOynB+XVkZBkH/JM6v9dh5rrOeHT+38Uvsv8AubUI/qejNHaV0noGjMGmbcPlhGJrnU4dUynyPRg8m4WXDLn5yvj7Lr/2doYm+WKurz72XlxcdyT1X1MOFVwj0wx0YaeoA5nZP3r3Y8R6EjE3Wmtd6oHW690UVdSO35JD7zD9Zjhu0+iuXRKa47JLEpI4jrvhTW0bpq/TD5LpRD3jTkD5TEPQfGPMb+S+XqNA4o+fn0rgrRyt7NzkEEHBBHRfCy42mfPplvIzqvM4kaKLmrg4kI42WaAvFZoyRWSkD3rIIlRkYkICAEAIBjogGFSjQpIIBgKoDAVoEgFoEgFUgTaBgrSQIhYQGqCrEwvOAVuMdzKW9dOHu7Jm0bOnmfFYzzXEUC2yuBhiRBAqAQAgBACAY6IkUapRtVoE29FpIEmjK0kCqxi6RRUV4mrtGJpIuGRHwXaMUzSRd09Pzb8pXsx4LNpG5cO+H2pNaXAU2n7bJUMYfy1Q88kEI8XvOw9Bkr2bMenjvyv9vl/sbSo9NcOeDekdE9ncLx2Wo70zDg6RmKWB35jD8RH1nfcF5JajNqLhj9kf92dFHcbpeLnLUyF8kpPcB3AeGF10+nUFSR6MePb10a9WVQPMQ847l9THjT4O6iYSsqOY4B6L3YsdHVIxs85wfe2XshA2kWk8wjp31EskcMLPilkcGsb6k7BankjBcs02oq2cy1ZxaobdK+n0/ELhOOlS/LYWnyHV36l8bXeYxxW3Hyzw5NelxFHKb5fq6+V0tddDDLUynmdIyIMJPnjY/ivg5dS8q9yPmzyObtmLeMheSUbMMoOZ12XFwOZSI7lycaKRcMrDRkgubQI8uyzQIkKUQWFKFBhKFBhKFBhKFDA2VQQwEKPCtAkAgGAqCTVpIEmhWgTaPJaSKlwTa3ZdKBSC4IgwMnC1FOTpAKiYRxmCM5cR77h+C1OSitqL8Fmei8tfcxdiVAIAQAgBACAEAx0VKMIUm0BVAk0BbQJsb4LaVhFzE0k967wibSLyCLK9GODkzokZiw2a4Xa5Q2210U9dWzu5YoIGF73H0Hd5r248CVylwkaUT0fwy9nmGi7K5cQ6n38BzLPSy7//AFpB0/Rb96r1zrZp1+7/AO3/AJOkYt8I7WJ6WhoI7ZaqSnt9BCMRU9OzkjaPQdT5rlj0zvdJ2/udoYq7MXWVYII6r6GPC0eiMDDVtUSDk48l78OPjk6xjwYepncRjK9sIpM6JFg97nZa31PkPEleiox5bNpWc21pxPsVlfJTW8i7VzTgsidiFh/Of3+jfvXztT5jFhe2PLPPm1ePDwuWcg1brC+6nkDrnWuMLDmOmiHJCz0aOp8zuvzuo188srs+Vl1E83b4NccS5xXgb3OzztyNg0lpO96kmItdC58DD+UqXnkhj9XnbPkMle3BpsmV1FHbDilk5N/dwstMdpML7xUPuR37dkYFO0/V5T7zh+dkHyX3ofT05Y7cqZ9FaBOP5nOdR6cutiqDHcKfljJxHNGeaN/o7+g7r4Wr0ObTN70eDJppY+0YQt36L57POQc074XLaRlMgglcmiEO5YBB3RRgSgBACAEAx0QDAVoDVBJoRAlhaSA2t2Oy1QKjAQtJWUqNC6JcAqNacLaRaLVq8iVmRyyinBa0/liN/wA0f1re/wBNfmQsl57bfIBQyCpQQAgBAJAAQDQDHRUox1VRSoOi0gTZ0W0CqzC6wRUXVOPeXpxxs6RR3nhH7P2oNSsguupJH6csrw17XTM/smdp+pGfhB+s77l6/Xx4Vtgt0v8A7s7RTfR6V0nZNK6GozQaTtkVG0jEtU736ic+LnnfHkNly9HJm92V3+XwdI4fmRUrKzmOSc83Xde7FhSR6IxoxFTUZJ3/AFr2wx8nVIxlROcbE/evXCB0SMdO97z7oLiTgDqSvRGNcs6xizSdd8QNOaYY+Caq+XXEf7zpXBzmH893RnpufJebN5DHh/M5ZNTjxr7s4NrTiHqDUrnwTTfIqAk8tJTOLWEfnHq/7dvJfD1Pk8uW66Pl5tTky9cGptwW4z6L5yd8nmt/JldNadvWo611FZbdPVyNGZHMGGRDxe47NHqusMEsjqK5OsMUsnSOsaP4V2S0PFTqOVt5rG7imiJbSsPg47Ok/UPVfd0PgpP3ZT36fQpfiNznqnNjbA3s44IxiOGNgYxg8GtGwX63T6bHhVQR9FRSVIxs8/xEFexIpaSTxvglp54o54JBh8UjeZrx5grGbTY80ds1aEkpKmc+1NoWGRz6mwODCdzRvd+w4/gd/Nfl9d9OPmeD+x8vNon3jOfVME1PM+GphfDIw4ex7SCD5hfktRglilta5PnSg4umWzxuQF4mjmUndVhoEVigCAgsgAgGgGFUBqgYGyIE2jyW0gSwqkEVGNC2kUqtauiRpFVkeRlbUQitFE5+zGOcR3AZXaGKUukaUTGPeIQTnMh7vqrwb1iX5nIs3EucXE5JXlly7ZAVSogKgEAIAQAgFhAACAYQEgNlSjaN1UUmFtIFRgWkgiqxq7wNI3/gLR0tdxi0lS1kLZ6d9zjL43DLXYy4AjvGQNl25UW0bindHtu53OWorHyOe45PUr6uDTKMEkfSxxpGJqKl3MST3+C9sMKo6pFvLUlxG4XWOJI0kWlQ8kgDqV1UUlZ0UTVdd6w0/pGDN5r2tqiOaOii9+d//V+iPN2FynrMcEYnnhjOB694u6h1Ax9HbibPbjlvZwO/KyD8+Tr9gwF8rUa+U+ujw59ZKfEeEc9actwd14G93J4rfyXNptFyvVwjt9ooaivq5DhkMEZe4+eB0HmdlNjfRpRk/g7BofgvT0jxV6zq+1kb/wCraKTYHwkmH4Mz6r62i8TlnzLo9eLSOUvcdILqeioW2+3UlPQUMW0dPTsDWDzPe4+ZyV+o0uixYVwuT6kccYKkYuSXcluy+pCJ1RjKqX3j0XWKCMdLKfe3XZItFnLNjO62jm2WrpjzdVuI65Mfe6OgvEPZXGDnIGGTM2lZ6HvHkV8/W+K02rjUlT+5ynihmVSRzTU9qNnuZoxOJmlgkY/l5SWnpkeK/mnlfH/4LO8d2fF1GL057ezDOC+QzzkVkAsgjylSgACUB4SgACqQJDqtJAk0JQJtWkhRUaMlbihRUa1dUjdFaJu/4LpCDbpFovJW09HHz10pa/G0DN5D6/VXolDHhV5H+xpxXyWc18q3+7SO+RRDoIT7x/Sd1K8mbXzfEOEY3yMOdySepXzU7ds5iVszYIUFQCAEAIAQAgBAMd6qRUiQ6IUbeqqBMBbTBUatopWZ3rvFFRv/ALP7scadJHwuLP2XLsnw0dIfiPW81QeckuPVfqMUPYj68VwW8kud8room0YfVOorRpylFVe6+KkY4e4wnMkn6DBufwUclXAc4x7OJ8QuOF2qsUGlonWmmc05qn4dUvG427mfZk+a8GtzvEkvujx6nVO9sejjlZUy1Mz5p5XyzPOXyPcXOcfEk7kr4Usspcs+dJbu2FHT1FXUR0tLBLUTyODY4omF73nwAG5UVydGqvo7PongPcJIY7hrWrdaoXAObb4CHVTx4OJ92L7cnyXv0+kll4SPRh0zn2dgtFFadO2o2vT9up7ZTOGJOyGZJvOSQ+88+px5L9BpvHY8XL5Z9XHjUFRZzuAJx3L60DrFJGKqnlxwN8/rXpiuC82abqrWFlsBdHUTGqq8bUsDgXA/nHo38fJeLV+Xw6Zd2zlm1WLF82aRb+JvbV72XWhZBTPPuPgy50X6QPxeuxXyNL9Uv1KzRqLPFj8l7qkuDcYZ4KujbWUk8dRTv+GSM5HofA+RX7PT6nFqIKWN2j6UMimrRZTv6rsGiykkwTum6jLZRM+OpCKXJLNJ4jPD77Ef+aRf0r+d/VP9a/0R8jWO8jZrLu9flpLk8JTXMBhZAYQCKAEAwFUBgblaQKgCqRaJsaukUCq1uy3RpIuYIC5jpHObFG34pH7Bv9Z8l6ceF9y4Rrb8kKi6RQtMVta5pxh07x75/R+r+K5ZNXHHccK/cw5GLc4lxc4kknJJO5Xgk3KTk+zKF1U7DdFNYoyCAFQCAEAIAQAgBAARFRId6pRoCTVUCQW0Co1dIlKjc77rrFlRv3AA/wCzRpP/AOYt/ZcusOTpD8SPU2o7jQWaCStutbBRU25D5Tjm8mjq4+Qyv1uN3Hg+unSOOa04zzZfS6UpjE3oa2pZl5/QZ0b6nJ8lra32c55P+k5FdK+uulbJW3Krmq6qQ+9LM8ucftKzNUuDztt9mJvTeSalP1oM/wCMV8fy/EofoebJwWBdhrz4BfGTs42etuF+n7PpfTdvltdHHHXVFJFJUVpGZ5HPaHH3ju1u+A1uOnev1ej8djWNSrln2cGCMYJ/c2eaoLmk5yfVfShhUOEeiK29GLqJepK9UUbNd1Xqaz6dpXTXesbC4tzHC33pZP0W9ftOAuGo1uDSxub/AGMzz48a9zOKau4m3W8h9PbGm10R29x2Zn+r+70b96/M6nzmbUe2PtR8vLrZyTjHhGjSxTRwCZ0cnI8/yjgcOPr3r5c8OSK3tOvueLbLst85O4XlbvkyzI2O93KzVJmt9Q6POz2Hdjx4Ob0K9ei12fSTvE6R1w5p43aZvdk1XQXbENQWUNWfovd+TefzXd3oV+88Z9Q4NU/Ty+2R9bBrYZOJcMv6lzmPLXNwV+h3KrR6W0WD5cuIXLfRzbNT1q4vu0ZPdTRj8V+C+pedW3+SPl6jlmAK/MS7PEQPUrkUSgBQgIAQDAWkCbW7LSCKjGrcYlKrR/phd4RbdI1FWXbjBRMDqv35D0gB3/6x7h+td28eBXk5f2NN7ezG19XNVuaZHANb8Mbdmt9Avn5tRPNyznub7LcAYXIz+gHChRKEIKCgQgIAQAgBACAEAYQDARFQx3qlJBVAkAtIEg0rSBNuy2ik2nAWolRsXDi51Nq1zZ7jRPayqpqjnic5vMAeU9R3r6PjcMc2phjl0ztgV5EZvUl4ut9uD667189bUHo+V2eUeAHRo8gv208EMb2wVJHvZiHM65XncTlRTEfqooWKosNUs5JqHH/BQf8AGcvhfUMduWH/AOTjqKb4MV9B3ovg4uWeVHsKzPLbDbGg/wC8af8AyTV/QNIv4UT7+Bfw0O43WgtlG+suVdBR0zPilldgfZ3k+QW8+WGGO6bNylGCuTOPa54xSSCSk0pF2Teny+dnvn9BnRvqcnyC/OazzEmtuDj8z5+XXOtsDkznXC7V8s80k1VUPOZZpXFx373OK+Hjx59Xk+7PnxjKcr7ZlrfaYoTzS8s785wfhH2d/wBq/UaLw0MT35OWevHiXNmZjbzNLXAPadi1wy3Hp0X3lhhKDjJWj0Rh8fBZVelo6kOmtxEUvUwvd7p/RcenofvX5/V/Tjnc9P8A2OM9I5P2msVVLUUtQ+CpifFI07tcMEL8zkwZMMnDIqZ4p45RdMpAYK4pVLcjF0ZqzahrKMCnnJqaYDAa53vM/RP9HRfd8d57PppKM/dE9WHVShw+UZ6CupqsF9NJnG5Y74m+oX6/T+SxapXF8/Y90MsZdGv6qe11xYQc/kGf0r8r9RSUtU2vsjxalVKjDHqvzTPKRI3KxRnsWFKFCUoDClAAMrVAk0bFWgVGALaiVFxTxPlfyRsLneAXohBydI0kTqKqOi/J0xbJUD4peoYfBv8AWt5M3oxah2Vvb0YpxL3FziXOJySe9fN3Sl+J2ct18sAoGPOyoQKJFGtApLBGCEBACAEAIAQAgGOiIIappIB3oCQ6LQJjqiBIdFtAktopIdFqIZlNIgnU1vA69tj9RX1/Df1uP9T0aTnMjZqiIB7tu9f0DJj+T6MlyW7ogvO4JmdpARDHcsrGibTF6zby1FCP+aD9py/L/U386P6Hl1XD4MGOhHiF+axypnkj2d6vfFO22qxUVHZIfnGvZSQsfLIC2njcI2g+byCPIea/Zf4x48UVH7H1XqfSgoxONamvl3v1a6su1bJVSnpzfCweDW9Gj0X53V58k5XI+fOUpu5MxRJxheFSdHIlTzzUr+0hfyu6EdQR4Ed63h1WTTvdjZuE9rtGx2i7UlWwRzctNOO4n3Heh7vQr9Z4zzWHUJRy8SPVhzJv3GwQwHOC0jHiF+jhTXB9CKtWjIUsW2ML6GKPp9Gkq6L+a20Nzp209xpxPGBhpBw+Pza7u9OnkvPrNBi1kakuSTxxyL3I0rU2hq+2tfVUOa+iaMuLG4liH5zR3fnDb0X4XyXgc2kblHmJ8vPo5Y+V0aiNivg7XF0zzqJVh52P52uc1w6EHBC74W8Ut8HyIXF2VKyWSomEkpDnBobnHUBb1OeeeW6b5NTk5u2WrhuvDKJzI4xlcyET1UJYsKAYCgJNAwtIEmtytFor09O6VxA2a0Zc49AF6MeNvl9FRCqrGhhp6XIi+m87Oef6AueXUNe2HQlKkWYGO5eRfmYsSCgQoIBjqqgNUFJYMggBACAEAIACAaAFSjCFHhASC0gNaQGCfFUFQLRSQViDK6N/tqtv9/H4FfZ8L/XY/wBT06RVmRulTF77l/SpLg+pJclo+Jeb07M0KOJVYqKomB14MV1GB/wQZ/7zl+M+qFWeP6Hz9X+I13OAvy3KPInReQ1bXs5ZTykDAPcV9XFrozioz+DpvtUEjeZpKmbG5cgtntI2XilGjm0Uz0XEnRA9SPFYfJE6M5YNR1dvLYpwaulAx2b3e80fmnu9Oi+14zzWfTNRlzH7Hqw6uWN88o6RYKq3XWDtaGoD3AZfC/aSP1HePMZC/oeh8np9UvY+fsfWxZseVWuzM00WDjC+i+DskZegDmStcxzmuHeDuuEkpKn0bSXyYnU3D+06ge+opwy23Bxz2sbfyTz+ewdPUb+IK/Pa7w2LP7oKjx5dJCbuJy/U2k71puqEF2o3xNfvFM33oph4tcNj6dV+fnodlo+dkwuDqjCPjOF87LgcUcmqLWVuCvHJUjmyiVwaMiWQMIQEoqJMGVoFzBFzZOQ1jficegXXHjUlbBb1lX2v5GEOZA3u73HxKzkzN8LoXRarysy+QygSAIUaAYGyEGAqijVBRXMyCoBACAEA8bIKABVFQ0KwwhBgIUktIBhASwqkAAK0CYKtlsYKsWEzL6M/tqtn9/H4FfZ8L/XYv1PTpf5sToFRF77l/T5RPsNFq6LyWNpmiLY8dyVQolUUtLXQNpq6nE0TfhIPK9n6Lv6DsvHqtBg1cduVfv8AJmeKE1TNYvujq2ma+pthdcKRo5jytxLGPzm9/qP1L8V5L6fzaZOePlHzMmlnHro1RxyS1fm3Bp0zy3XBcwyOYzB3avTj1MocMu5g57XdCkpJ8i7KZHVcGCJGywzLLmjttfPRVFwipJn0tPgSzBvuNJOAM+Oe5dcOKck5JcI3HHJq6Iwzy08jZoJHxSsOWvYcEehXaGWWN7oumWEnF2jp/DPUtVeqiW3V7GvmihMonGxcAQMOHjv1C/ceC8zm1L9DLz+Z9bS6h5HsOgUzCHDwC/RnuRlqUZPTvXDJKlwWjP8AY09Zb30FZTw1VHLjtIJm8zXHx8j5jBC+Vnwxm7+TnKKkuTgfGrTdv0zrSW22ztfkxp4Z2tkPM5naM5i3PeAehO6+FqlvwKcu+V/Y+Tniovg5zONyvzuRcnkLdy8zM0LCwQYVoBhECtDHzZJIawfE49y6Qiny+gUKqo7QdlGOWFvQd7vMrE8u7hdCyicLiRiCzRAwqijAQAhCY6KoUCoQwqUoLkuDIKgEAIAQDHRVItjQIEKMdEAwqgNUDHRVIEsY3WgHMgDmQACqgjNaH31da2+NQB+or6/hH/nsf6np0382J0yeLLnEDqV/WJRo+5RbOi67LDVGaKRj3KxRCTY902ii8pnPicHMc5rgdnNOCFpu47WhGJitQ6dtt2a+plDaOoaOZ9SwANI8XjofUYK/N+T8Lpcyc5PYzjl0cJq7o5pVxsgqZYI6iKoax2BLESWv8xlfz/NjWObjF2j40kk6TsoOyNwuDdHOy7tNFW3OrbSUNLLUzu3DI25OPE+A8yumnxzzy241bN44yyPbFWdJ0xw/oKPlqNQSCsn6to4n/km/pvG7v0W7ea/ZeP8AplpKeo/sfVw6BLmZluIJYzQlwpo2Rxwt7MMjjaGsYOcbNA2C+p5nTY8OgexVR21UVHE9vBxkjcr+eUfDRvfBRmdU1X/wL/2mr9J9N/1T/Q+h43+d+x2OmZv9q/dN0fYMnSsxuvLkfJfgzltaCAPMLxZHRzk6Rxn2lxjiPKP+j6T/ACa+Bnf+WX6v/k+XqOTkM/Ur87lPAy2cvKzNiWAAVBNjS4+A7yqkCE0vMBGw+4P1nxWJzb4+CWW/eudUQFCghljHRCoEKCAmOi0BhVAbR1QFuFzMjwgEgAIB4QEgFUWgwgDCFGArQGFUBjCtAkAAN1oCzkFQCQAgDfuRMFWB743tkjeWPactIOCD5LpjyShK4ssZuLtG52HWsvM2C9MdUMwAKhn8oP0h0d+K/YeL+p8kHs1HK+59DT6xx4nyjcIjT1NOKmjqI6mB304znHkR1B9V+202qx6hXjdn04yjJWiHZZK7OJUipFCXfCMlXhKy0Ye96ltlq5o+YVlUMjsY3bNP5zug9Buvz3kvqDTaT2w90jy5tXjxKlyzQ75fa+8OxUycsIOWws2YPs7z5lfh/IeW1Gtl73wfJzaieR+4xXR2wySvlcuRxts3XTOg6mtjbV3qV1upTu2PH5eUeQ+iPN32Ar9FoPp3NqqlPiP+57sGjc1c+Eb5a6ajtlI6ktlMykgdjnDTl0nm93V34L93ovF6fQpRxx5+59THjjBVFF5E45JOSvoy6Opidf76MuJ/vX7YXwvqD+gkefV/ymcfA3X80Pgo6DwPaP4UVnlQP/bav0306v8AMWfR8d/NOxQAAr9vLs+xRkqYZIA8F5MnYMxbPdb5BePJ2Ya4OI+0fKH8TKhvMC5lDSteO9pEfQ+a/O6qVYkl+f8AyfJ1Lps5NOdyF8DIzwstivOzCBcyg0EnARWwRmeB7rT6+arnSpEso5K5dGUCyUAgHhCIEKMIUlgKgFQMKoDb3rQKAXEyNKAsJQABVAYCjNEgMqoBg4VoDCqAIBhpVSBLAbvjK0CBJLslQC6HyWWwGVLA1QAQE2nC0gSa4YWiourfcq23z9vRVD4Xjw6O8iOhHqvZpdfn0srxyaOmPLPHzFm82TW1ulgcLtBLDO1uQ6BvM2Tywd2n9S/aaL6shPHWdcr/AHPp4vIRa965MNqfWlfcWPpaEG30Z2LYz+UkH57v6BsvieU+oM+quGP2xPLm1k58RdI1E5zt1X5pts+e3yZbT9hrrseeNohpx8VRLswen1j5BfS8d4rNrX7VS+56MWCWT44N8sdmtNoLZKaM1FUP98zNGR+iOjfx81+68d4PT6NbvxS+7PqYtPjxc1bMu2Uk7uJPmcr9BF8Hf5K0b9/JVG4lzE7ZVGqZitfyBujK5r3saZTGIwTgvIeNh4r4X1HlhHRyi3yefVcYmmclaN1/N0j4iR0LgeCNRVjv+YuH+O1fqfp3G/Wv8j36FVkOwQjK/YSPs1wZq1wNMMlTPLDTU0QzJUTPDI2Dzcdl87U54R/U5TlRputuL1utEb6LSELayqGR841DfybD4xx/S/Sdt5L42o1Npub/AG/8s8eXU7eEcJu1xq7hW1FdW1D6ipneZJZXnLnuPUlfA1Op39Hzcs9/Ji5DklfNm7RxKRXGyIFkCc7kGB1KN0Qou6LnZBKAMIQAhUNCggJMVQHgqsDA8VUCQG6oJNB3VoFsuRKBBQYQUMBAgQpJo2VSA1QGFUgSa0kdOi1QAuAGG96lggFGwBUsEVkAgGOi0BogPKoAFaRLJhC2SB5Rlai6KuSvR09RWzCClhfNKejWjP2+Q813xafLqJbcas1GLk9qRtNo07R0ZE1yDKyoHSFpPZMP5x+l6dPVfr/G/TUIe/UO39j3YdIo8yM58ozgENaGjDQ0YDR4ADoF+oxqOOO2PCPXF1wTZJnfK6qRu7K8T9xutqRpIv6VrpAeXo0ZcScBo8Se5dXJRhufB1SSVswV51pRW8up7aGV1T0Mp/kWf0u/UPVflvJfUuPH/DwO2ePNrFHiBo1zr625VbqisqXzvOw5ujR4AdAPIL8dqNRl1M9+SVs+bKc5u5MKanc7uOT5Lvp9K5MkY2dS4N2Gshkqbi6F2JWdjAAN37gkgeGwC/X+J0r038SfB9TR4HbkbzftWaa0rTOZUyfOd0HSjgcOVh/5SToPQZPou2s10v8ATwv/ALo9GTUrGq7OOaz1ze9T1ObjO1tMx2YqSEckMfo3vPmclfnM+ucfwnzcuplM1eabmJ3XycudyPHJ2+S3e7ORleJyMNlEnqucpWQiuZExF3KCVBZTcSd8rD5IRcsksSAaoBQoIUYVA2qgkOiAa0gSHVUEmqii2AXJEHgJRQwEoDACUQeArRQVoAOqJAqYDRl5wtqIIPfzDA2Cy2CB2CywLJWQLJQBlAGUAZKAYJygHlWwMLSZCQSxRIHbGVpWirg3HTl2twoxRQMbQyOxzAu/lXfp/wBBX7jwnk9DCHpJbZP/AHPp6bNjUa+TIvcWuLXZyF+kVdo9Qmuyd1pMyV4nHYAZPgukWdIq+inc7tRWpv8AZD+0mx7sEZy77T0b+Pkvm+R8xp9HHu5fYmTU48S55Zqt11DcLoDDI/sqXO0EezT+l9b7V+L1fmc+tVS4X2PlZtVkycPhGOERLsr5yg3K0clZf2+3TVUzWRRueSdgAvq6Px2TPLhHWOKUujoFi0/a7PE246nnZBH1ZB8T5PING5/DzX67HpMOigpT/EfSx4MeON5S21XxErayF9DZWm2UGOX8m78q9vg53cPJuB6r5er8rdqLs8+bVN+2PRob6hxyC4lfncmrk3bZ4nJv5LaSTJyvLPLuM7ikXri5GbIl25XJyIUy5ZsgZPipYIuKy2Qp5KyAJJUM0CFGEAIVAhSQAwtAkAEBIDZVIBgLQJABVBFQNGFqilsuJAQDQAAlAeFoEmMLjhaSYJFzY9gAXeKl0Ci5xc4lxJKzuBEkLIFnZLIJQAoQEAIAVKAQDyhQCAk0qoDyMrSYHgOG6JkMnbb1U0bBE8meEfRcd2+h7vwX3dB5vNpVtbuP2PTg1MsfD5Rn6W7UE0JlFQ2PHVsmzvsHf9i/Waby+ly43NuvyPbHU4nzZjLjqOdxdFQNMMZ27R38of3V+f8AIfUc5PZhVL7/ACcMmtlL2w4RhuYvyXEkk5J7yvz+55G2zwu2+SpAw56Lrjx7pUbUbNhs9kmq4jM4iGnZ8crzho+1fpdH4pThvyuont0+n3cy6MyNTW6x07qex07JqkjDquVvug/mN7/U7eS9uTy2n0sfT06/c65dVDEtmJdfJqVxuVXW1T6mrqJJpn/E97sk/wCngvzOo12XLO5OzwZMksnMmWrpiQV5HmZzTKJceq4udiyDn5WHIlkC5Ysgid1myCUsCJCWUjkb7rBBIQEQBAMdEKgQoICY6LQGEBIdFpAeFQTaCqgioOi3TKWoC40QePJKA2tVSBIDu71rY/gE8RMae0PvfVC6Uoq2Ck+RzttgPALjvb4BTJwFiwRyfBSwJQlgoQFQGFLLQISwVAIARFQKhsY6IEAVRSSoG1APKtgG9VpSrohJTvkpVgxzbkBenDXRqJlI30dIwSTflpOojZ0Hhkr7WPJh0sVJ8s7Rko8lK4Xeqr2NZK8NhZ8ELNmN+zx8yvJqvJ5dQ+Xx9iSzSnw3wWTpMjqvn+qzjuKZco8hLI8y57hYi7qpYI5WdwBSwJQCJ2KAgTlQgKWSwQAgBAMdENAgGArQJBUElUBt6K0CQ6Kgm3qtJFJjougLcA5XBESJMaXHotqNloqFjWNLpHcvktJbeyFJ85xiNob596PICkSTuSSVwbsEclZsCyhAys0QFQCAEAZUAIAVAIAQAgBEABVKiWVSjadkQDKoDKAk0lVAkHEKrgD7TIwcrTk2CLXdUTFgSSpZAzlGyiKzYElgFABQCygEeihCKhAShQIACAeENAgG0ZKqBLCoGAqgMKoEmgKgkFSk2jbK0ik+ZjBl5xnoFvckQj2bGDMz+XwGNys7EgRdUta0thaGjxPVZlmVUkC3c7mOXEk+K5bm+zJE4xsoUipZkO5Z+SgqQFACqCBKFAlCgQAgBACAEAIAVRUAQDQlD7kNAO9EABVsDC0iDCAYKiZRDvytWAUsAoAKAjupYGFQLKgDuQC7lALBVIGFCIMIaAIRDQMEKSaN1aA1QSCtAYRAkOi0BtVKSBDWFx/81U65BbucXkud1K5uTbIwc4k75J8So5Nksjus2UiR1UsgJ2SwToAgMpY9O36+CY2Sy3G59jgS/JKZ8vJnpnlBxnCAyn8XWvf+JWo/5sm/dRFQHh1r0f8AsXqP+bJv3VQH8XevP+Jmov5tm/dWU2Ux1+0xqGwxRSXqyXK2smJERq6V8QeR1A5gM48loFpZrVc7zWfIrRb6u4VPIX9jSwulfyjq7laM4HioZMxVaB1tS0ctZVaRv8FPCwvklkt0rWMaOriS3YDxUBreFQA3QGfteitX3Khjrrdpe91lJKMxzwUMj2PHiHAYKIFjfLNdrLVtpLxbK231DmB4iqoXRvLT0OHAHBwVaBe2zRmrblQxVtu0te6ylmHNFNBQSPY8ZxkODcHcFSyou2cOtevOG6K1ET5W2X91LBL+LfX+cfwJ1H/Nsv7qpSDuHPEAOx/AnUf82y/uqWQxl+sN6sMsVPe7VX2yeVnOyOrp3ROc3OOYBwGRnvVXIshYrDe75NLFZbRcLk+EB0raSndKWAnAJDQcZQlmaPDvXvJn+BWo/wCbJv3UsCZw716R/aXqP+bJf3VUyogeHuvQTjRuotu75tm/dRFMBV089JUSU1VDLBPGeV8crCx7T4Fp3H2rQKOfHZYsGxU2hNb1MbJqfSOoJIpGhzHst0pa4EZBB5dxhE2QrO4ea8AydF6j/myX91WwRbw912dhozUX82TfuqAm3hzr4nH8CtR79P8AW2X91UGrzRSQzSRSscyRji1zXDBaQcEEeOUKZazaU1NeaM1lo09drhTh5YZaajkkZzDqOZoIz5KEMdcKGtt1bNQ3Ckno6uB3LLBPGWPYeuC04IQFDuV+AJQUX9kst2vdS+ms9srbhOxnO6OlgdK4NzjJDQSAhSV6sV6ssscV5tNfbXygujbV0z4i8DrjmAz9iApWi1XO71wobVb6uvqS0vEVNC6R5A6nlbvgIQz38XevA3J0VqQDx+bJv3UTAhw913/xL1H/ADZL+6tWCTOHmuzv/AvUf82TfuogWl60lqizUZrbtpu8UFKHBpmqaKSJgJ6DLgBkrSZTDYRIDHRUDb356KlKcjub0Cy2SymSsNgWTkrLIgyVALKEBACAB1VSCPWf+p8Pc2HWnK9zffo+hx3SLSjZpI7fxY4z6W4b11DQaldeHz10Lp4fkkAkaGtcWnOXDByEqjXRozvav4a+Gpv8CH76tohB3tXcNgM8upz/APZj/OJaIcU9qnjBprifbtP0+n23QOt0s75vlkAYMPa0Dlw45+FZ4IcW0zebrp2+0l6sldNQXCkkEkE8TiHNcD+sHoQdiNlGgfQDgNxjtvFDTTmSllLfaaINuVATljs7GWMHrG7w+iTg92d44p8M0lZ5r9qTgodF10urNM0z3aaqpPy0LW5+b5XE7f3px+E9x93wWpRrgONGN9mHgnNxEvHz1fmSwaWopcSlpw6tkH9xYe5v1nd3QbnbOxvoiR6p438ULLwk0XC2np4XV8kXY2m2xe4zDRgOIHwxM29eg3JRrbwV/Y8B6m1BdtUX6rvt9rpq64VchfNNIdyfAeAHQAbALK44M0enuDftF6H0fws0/pm5R301lupTFMYKYOj5i9ztjzjOxC1GkDo+hfaP0LqvVVBp62Nv7K+4TCCAzUwazmOTuec4Gy1aZUdA1/ra36K0tVamvL619DSlgkFO3nf77g0YGR3nxRx4NPo5Q/2sOGz5Sez1Njzox/nEVJGDz37UvEqwcStXWi6afFeKejtxppPlkXI7n7Vzthk7YIWPkqVnQv8AU+yWag1i5rnNPyOl6HH90crSZUj0Fxf4xab4Z/N7NQi7SOuLJHQfJIhJswgO5suGPiCjj9gzn0Xta8OM/wC19UfZSN/ziUZM3oT2kNBau1dRaeonXukq66Tsqd9XThkbpN8NLg84Jxtt1WkuCo1n239IWq6cOnayEEcd4tM0TTUBoDpoJHhhjee/BIIz038VpxpFZ4leMxu9CuaVkPqFw7neNA6d5pZMC0Up2d4QNK6OKSNUcnq/at4bNndEBqY8ri0n5EOoP98WYtLtGSMXtW8Nubdupv8AAh++j56LRJ/tXcNmSNe0amPKQSDRDx/vilcCjxJfaxlbe6+tj5uSoqpZWhwwcOe5wz54KhD2z7Csrm8FpwHuA+eKnYE4+GNaik0EYf2zeFAv1ok4iWKAuudvhDbnC1uTUU7eko8XM7/Fvoo1RaPF7jkkDcBZsyVKeGSeVkMMbpZJHBjGMGXOcTgADvJOFUVH0D9mPho3hlorFY1o1Dcw2a4yDrHt7sAPgzJz4uJ8AtKFlo49/qgb3SX3RxLi7FJVdTn+6MRxFGk+xTkcdqYglv8ArXWbg/mBZolHsnidxDs/D3TAvuoZLg6kfUNpmCmZ2j+dwcRsSNsNPeq40U5W72sOHGMNi1Rjyo2/5xKAx7V/DcR/BqjPf/Ybf84lMUjnXtF8etHcQOGE+m7I2+fLJKynnBq6cMj5WOJO4ed9/BVRJSPMvctBg1ARldsWjp3qNiyGcBYshFQpHvQyNZAIAVAIACFR6q9geQx0+sfN9J+Ei74I22dInRuPPB1vFK9Wuvk1GbSLfTPpwwUva8/M8u5s8wx1xjyXSWL7CRzqX2SoWgFuvyf+y/8A+1z9BmUjWuJXs4N0joG8anbrEVrrdAJfk/zfydp7zW45uY465WZY6Qrg89NHK4grn0ZZMnA2GUIZPRmpbzpPUtJf7DVupa+kfzRvG4I72uHe0jYjvWIypmke/wDhXraz8VeHjq+WgaYp2Oo7nQzNLmCTl99m/wATCDkHwxnBC98ayxOi5RU1zqvT3Cbhya+G29lQ29jaahoaVmA55zyMz9EE5JcfPqcJkj6cBVI8D8QNXXvW+qavUWoKs1FZUnAA2ZEwZ5Y2D6LWjYD7TuSvJRzs1/J6YWPkEgdsFbQN+9m9/Jx10g4dRcmn/FctQVsI9Ye1ZKXez9qAk781L/lmr0ZY1CzUujwcCckryGQHVAen/YFlEd51iT/wSkH/AIj11xR3MsTbPbA0Lq3XlXpo6Xs77g2jjqBORMxnIXuYR8RHgV2lj5K0cIi9n7i5nI0jL/hcH765+mRRNv4M8EuI1o4q6fvF8sjbbQW6sZVzTSVMbshmTygNcSSeiLHL7FSO3e2BVxM4D3tsj2tdLNTMYCeru2DsD7Gk/YumRVENnhAn8k7I+ifwXngZR9MtBPxoTT/vEf600o/8FoXqWPcjqujzxN7JtPLUyyjXzhzvc7/czOMkn665vTszRTf7JkLXe7r4n/szH/7rPoNEpnF+OGgG8OdYRafbdxdRJRR1Xbdj2WOYuHLjJ6cvj3rDVEfRz9259FhmUe3/AGH38nBSbzvFR+zGuuNcG0dQtetrTc9Z6h0Y17Y7paOzMkMhB7eCRjT2gHeMuLXDzHcVpLc6YXZ4u9pvhW7QesDcbVA4aduj3PpcDank6ugPkOrfLbuXKeJxZGjfPYu4YiruP8Yl7gzTUriy0RPbtJKNnTYPUN3DfzsnuXSGO1ZUj0bTa4ttw4kXLRdAGz1NqoWVNdK1+RE97wBF5uAPMfDIC6RSfRUeePb2fz3TRx8KSq/bYsSVEaNK9i9/JxvgP/RdZ+wFiCuVGV2epeOGhTxJ0dHp83X5tEdayp7bsO1+EOGMZH1vFenJhvo1Rxo+yTF2eRxA38Daj++uHosFpN7J5jhkf/Dpp5GOdj5txnAJ+v5J6TIeZGjbdZapGQz3LKZQJWvgFHvO65AM9yEEgBZTICoBACAEAeKIqPUXsMHko9XHxkpP2ZF7dGrbOkTJ+1RxL1lozU1ipdM3026nqaF8szOyjeHOEhAPvA9wVzy2sSfJx6T2gOK2P7cvupaf91edZjNmM1Dxm4i6hsVXZLxqk1VvrI+znhMELeduQcZDQRuB0WHOybjQBhxOHA+hys9kHg4wgN94I8M7lxD1MIWh9NZ6VzXXCtxtG36jM7GR3cO7qVvFhc5FR7Ovl80jwn4etmMTKG1UMYho6WEe/M87hjfrPcdy4+ZK9y240b6FpTVWleKug3zwRsq6Cri7CvoZxl0LiN45B497XDrsR5ago5VTNXweP+PXCyt4dXsS03aVVgrHn5DVEe809eyk8Hjx6OG/ivHmxPGc2czZkjcrzkA9VUDfvZ2GON2kj/0i39ly7YnyVI9Ue1RJngHfGeJpv8q1erOqws3JcHhkd6+ecxjqgPSPsLP5bxq0eNLS/wCUcvVpFcmaizrHG7jBHw0qbVTyWJ90+cWSPy2pEXJyEDvac5yvRkkkabLbhBx007ry6yWeeiksd0cM0sM07ZW1Q7w1wAw8fVPUdOizikpOgmbbxK1DqPTunJbtpzT0N+kpwXz0xndHJ2Y35mAA85He3Y46ZXfIti4NPo8a8XuK2puJMsLLr2FJbaVxfTUNMXdm12Mc7id3vxtk9O4BfPySs5M54/8Ak3bdxXFEPo/o6pdHoOyEHdtppv8AINX1scPZZ1XR41dx84rCSZv8MngNkcBmmg6ZP5q+c8rbZkt3ceuK5cf/AE1l/wAHg/dU9VmLZp2stW33V92F11HdfnCtbC2Bsrgxp5GkkDDQB3lYlKyWYXl71KKe0PYunMXBuVg3PzvUH/FjXswQtGonGOPGq7ppf2orpqS0y9lV0clO5oPwyN7Focx3i1w2K5OWzIxVHpy2VOl+MHC+OSoh+U2q6RjtoufEtNM07gO+i9juh8D4Fepbcis0nuMbxm13buE/DmGKz08ENaYxR2WkaPdYWt+Mj6rBufEkeKzk244UHwcc9iiqmq9c6qrKuaSepmt7JJZZHZc95nyXE+JJyuWHkiKnt1y8110k3wpan9timeOxhs072OyRxoicO611f7IWMHMzMeWegvab1ff9I8Pqa66duZt9W+5RwulDGuywteSMOBHcF7dXLZG0bbo82u4/cVuU41o77KWn/dXg9VsyWp48cVnhzX61lIcCCDBDuDsfop6jIjnAc0kgPafQrCkmKGURCm8o2CCyAQgKWQFEqAKgEAIAQAOqgPRXsdX6z2ak1P8AOt3t9B2klL2YqqlsXPgPzjmO+Mr2aPJGLdnSDR2y66i4a3Spjlud20hWyRM5WOqZoJS0ZzgF2cDK9zlifbOjcSma/hK5oPa6EHoKX+pZ/gkW0h84cJcYMuhT9lN/Un8ElxOI+1lPo6W3aaGlX2FzxLUmo+bOyzjDOXn5PtxleTO4f6TEq+Dj+gtOt1PqWntUt0oLVTu96orKyZsbIowdyMn3neDR1K80EpOiHs6xaj4YaB0UKC1aissduoIXSFsVZHLPO7GXOIacvkcf6B0X0YThjXZpLg8j8Y+It14iamNfVl8Fvgyyho+bLYWE9/i87En7OgXgzS3ytEso8Jtd3Xh/qmK8W4mSB47OtpS7DKmLO7T4OHVp7j5ZWsOTbIiZ63uWseGOudH/ACO5X60PttxgBkp6mrjimjPdkE5ZI0/rHeF9B5MU1yztHa0ePOIunKfS+p57bRXihvFER2lNV0s7ZGyMJOObl+Fw6Efb0K+blik+DjPhmtLkjKN34F1tJbuLema6tqYaamgrg+SWV4Yxg5XbknYBdsVXybi+T0b7RGrtM3bgxeaGh1DaaqpeIOSGCrY97sStJwAcnbJXszOMsTSZ0lJUePD1OF85HFAEKd79j++Wix3HU0l1u1DbxLT07YzU1DYufD3ZxnrherRySbssWh+2DfbRerhpmS1XahuAihqA801Q2XkJc3GcdFrNNM02jhLaiSB7JYJZIpGODmPY7DmuHQg9xB715U2ujB6y4C8caG/2b5n1lcaahvFIzLa2olEUdYwd5cdhIO8fS6jfIX0tPqk1UzcZ/c1Dj/ozRV5ZU6r0bqPT8dx3krrdHcIg2o2OZIhnZ+2S36Xdv14Z4Y3zFhtM87neMkd4XlSMI94aX1vpCHSVnp5tU2Rj2W2nY9jq6MFpETQQQTsfJfWxZcahTZ1UolGGt4SBp/KaFdnfLjTErnWEu6IR1XCME4k0J6f2MqvRJcSk+r4QfKG5foXPMMjNPjqq1iotRPE95MXzxXdjydn8ol5OT4eXndjGO7GF8yTt8HF9np32WNWafs3C59Jcb9a6GoNynf2VRVsjfghmDgnONl7tPOMVyzcWjiftF19Hc+Ml9raCsgraaR0XJNBIHsdiMdCNivn5vdkk10Zky54K8Wb1w0dXxUdHDcqGtDXPpZ5XRtZINhI0t6HGQfEei3ins4Mp0Yjipru68QdVPvt0YyACNsVPSxuJjp4x9FueuTuSdyVMk9zs1Z0X2Pb7aLJqXUMl3ulDb2S2+Nkb6qdsQe7ts4BcdzjdddPNRfJYlb2xb9Z73dtNvtN1oLg2GmnbIaWobKGZe3GeU7LeslFtUySZrXsr3a32ji1HV3KupaKn+bqphlqJRGzJaMDJ23XHTySnyTG+T1Pd9W8P7hS/J7nfNLVsAcHCOoq4ZGhw6HBPXdfVlkxSjTZ6Ht+TFNuPCTl2foT/APG/qWE8BhbRMuPCTO8mhfvpv6lJPAHtRzf2larQEvDJw047S5r/AJfB/uf2Pa8nvc3wb46ZXm1HpuNxI2qPMLnYC8aOZEnJWWyCwomASyAoAVAIAQAgBACAfu9S0O9QpQIOa0nPK37koEhyj6DfuVA+VuM8jfuQEm8oGzQPQIUgcE7gH1UITHIBsxvqAqkVMjsMo2QYdjuUQIta3mJLQfsVpFXBIFudgB6KB8i2z3KogEA9eigIgNBOGj7lpOgS2WSofcqgRdhw3A+1VAQAHQAeihCROQhA2xg4IQEWhoz7rfuVRUTDu7CFIuDCc8rfuWRwSAYG/A37gqCLeX6jfuVQE5rTvyt+5QgNyAoRhgZzgfchQG3RUhJpwhUTByFSMRDT1AKC2R5QMgY+wLLFksDvAPqqjSFIGlvwN+5UWRjDAN2NP2ICTWs6ljf+6hSXuAHDQD5BW/gFM+CEBZICgDuQtAqQEAIAQAgDCAFACoBACAkeiAjnuQBjzQCBQDQAThqAbR7pQCQAgJfR+xARQAgJD4fsQEUAIAQAgBACAEAFQARhUAgBACAEABAVB0QER1VAD4isgaoA7hAQacDClFJjoVRZE9SFQLCjJYDoVEF0CMDPREUSpAQAgBAbBobTJ1PW1dP84R0IpoO2dJIwuGM4xt08crWHH6loqM3DoKhqz8ntmtbJW1bxmKBvMC8+AK6rFF9SNUaTcKSqt9wqKCsiMVRA8skYe4heaScXRkq2enpqu60tLV1baKnllaySoc3IjaTu4hVEKl/o6WgvVXRUNcyupoZOWOoYNnj/AE2222WpdgsFi2CYye5Wy0R25uiqFGXqbBcKbT1JfZY2ChrJHRwv5xzEjOct7uhXRx4sUYc7ErjfIoFognbNKzbBuN/0PWWfSlFfzWRVMFSIy5rIy0xc7cjPj4L0SwOCspqkML5pmQxNL5HuDWNHUknAC4/NBGy680VV6SjoHVdbBUOrA73Y2FvIWgZBz16/qW54nCPIo1ZxxsufyKG0ZGSgojvnAVFE3bNG6EoiMHvRFon2Z5c4VoUUzkOIUIS5SRkDZEy0JoJVFAQQcd6hAwoDL6QsUmor9Fao6llMZI3v7R7S4DlGegWoY3kntRqCtmyS6FsjMsdr+yB7ThzS0gg946rr6Ff6gkajfqKC33eooqavhr4oiA2oh+CQEA5H4LntojRYrKVkQwMjKAFOQTDDjotJCgceUKcloTd0XIoeACVaFDAUohkbfZLhXWW4XimjYaO38oqHOeAQXdMDvVjFuwT0za7ZcYbjJcLsygdTU/PAwtyZ37+6P1Dx3VigYp3ut3GMrLLRTBBPelspMjHVWrMi93zUqghd6gDKFsFSAgBACIHQ+BkbprlfIYxmSS2OYwZxlxOAPvXfSq7NIeneG2p6S90FVcWU9BS08rJpJzUsPKGkE4367LPoe67NGXt0entWcUNR1M0ENVb229xbIRnBZytMjf14XT2yySZDAw3DTN91BYrXbNK0tvpGVzGukMhfLURnAxJ5959VIuMnVGUXlDZ7HUa+1Rpd9FTRmftGW5+P5CRu4DfDr+pFGMsjiGYnhfYqapu1yrL5SNmobTTSSVEUnQvGQAfuK5YY7pO/gqDSNTYaegq6mbT0t6vMkv5Gj7BxgijJzn3c79RjHcukIxrqymV1PZ6Gs0T/AAoGmjYaymrGRS0oa5kczCeuD+PqtOClj31RKM3fdSWePhvZKx+lLfLSVE8rYqJ0ruSAjPvNPXf+laeSKxrghr+m7DS23R8Oo5rBJfq2tmc2mpQxzo4mAkFzg3xx/QuTVRUkrKkT1DYqa66Lrb+zTkunrhb3tMsAjcyKaInqA7vGVqUE8e6qZGc5cA5rh5H8F5V7ugjvUUkFbTWjSFc8Np7vp9ohJ+jMzBafu/BfRc48R/I0aHwvs7INX1Vwu7OzprA189SHdO0bkNb94z9i444e9v7Ci/4ozVd701o2oeM1Fd2pHq9wAH2dPsTLLekyMur3bbZpaqjs9v0I/UL4Y2mrrp4ZHB7yMkMwMDCmSsb9sbFFjqDR9pj1Jp2WNk9utV7Le0glPK+mdn3mb9M5GM9Mrc8aTX5kLu+vs1jvM1tu3DhkVnY4xitYx/aubj42v6Z7+q5v2tquDVGI4fWe13EXyuit7rvLQN5qKgldh0rSThzgOpAwPD9SkI90rFFjqOsstVbJIZ9LPsV4jkHYiBhbE9v0g8O3z6KSlHqUaIkZSx1VopLDSNtGi5tQ3A/7enqqZzmsd9VnLkY/0PVbtJe2NlojrjSVLLctOTWmhfavnsBslK8H8hJzAHY9Nj08lJ4rarixRdaguOkNN3SbTcWkqS4xUuI6mqnlcJ3uxvykdCPuytravaSg11pu0vq9I0en4I4I7nF7svL70gJbhz/FwBKy406KVb1HbLJc32i38PXXajgwyasnhkdJKe8scBj+jKr9rraLX2Nc4maag07eIPkQlbQ10AqIGS554werDnfY/iueXHsdoj5K/BUf7IVKeuIJj/iq6Z1ls1i/EXJ0Tb56ycu1tYIy6ZxIe45GXHYrp6CtuwitwtsFnrNY3i33RtNcKWloagtlaCWktIAlaO/bJCzjSc2mZsuNKVmjb/eIdMnSENNT1IMVPWiYuqMgHDnnxOM7d60pRlLYkWix0Zpq1w/P931A2SottjkdEYmnHbyZw0HHd028/JYjBU2/gvBD580XeqOro7jp2msEjYi6kq6Pme7tB0a8d+fuWd8emS0zK6bpNLUXCqm1HebMytqWXCRjGBxZ27/ose76g3JA8FuFKNgoaYisWsblfqBtgorbU1VGJLe2HOIZIxuGnwdsTt4qxUZ7k/2MmL4V2qgkrbpd77SRz0FppXvlhlBLXSnIa0/cVxwRbbstGVsFJppnDap1Bd7RFUzx3RzWRsJYZCQC2Iu+izc58gu6SUbF0XNkj03rq3XC3RacpLLdaandUU01ETyycvUOH3dfHZIJZEy3ZX0Nebczhle3v07Rvjoo4WVMZe4Csd9Z/gfRaxSj6bQpGF0pTWi9s1hcHWalp2Q0HbUcDSXNpnb/AAk792VyiqTJQrFb7HZdCx6tvdvF0qKycwUVJI/ljAb1c7HXof1eKkGorc0VIr0tDYNaadudTa7JFZrva4e37OB5MU8e+dj37H9S3UcibSohcw0+l7XwtsuoLhYoa6tkqJWsbzFgmPM7HaHva0Dp3rMWlG2OizvNLYtR8PKvUlvs0FmrbdO2OaOA+5I12O77QQfLG6y2pRui9qznvcuKOaBUoIAQAgBAb3wbmihq78ZZ4oua1vDC+QNyc9Bk9V007cbKmaO+eaSMNfNK4Y3Dnkj7lmTYs3ngpNDFdL6Zpoog6zThpkeG5O2AMnc+S1glbZVI1/QcrIdWWV8j2sY2siLnOIAAz1JPRWHErMovtXXM0HFO4Xejka8wXAysc12Q4DGdx1yMhSUqnuRTdOItdZ7ZpSvFmqYZZdSVbKiVrHgmOMMBIODtk9x8Sus2oRco/JSz0tPVVHDRtBpa8U9tvAq3Prfy4hkkZ9HDzvjGPuwrCTliqLpiyvfHSQcH7lRXHUEF2ubKyMy4q+1MZ5hhjSd3YHXG2SUcXDFTdsrMZQ2+PU/DKz2+huFuiq7dUyuqIqmoERAIOCM9QVykt+NJMiMhpe5S3nQFNY7RfzZ71b5H8jXVHYtqYiScc3ln7x5rt3DajSMJq+C72ywSx3zWdRWV1Q4NFBDVGZhZ3l5zt9y5STS5ZGjQ2E4PofwK4xfJk6NxPuZo6jRtbbaqJ89Ja4n/AJOQO5Hgg4dg7HboV2ySpxaBkuJN/s40w19lmjM+pJmVda1kgJjDGgFpA+HLu4+a3kyRS4fZbMXq24RQ6H0HUxyxSy0odI5jXglpa8EBwG4z5rM2lFULNgvbr1qas+e9JaybTUdS1rpKSS4mA078e8OXO3/n1XecXNe2RUzUtUChkvtrs9y1lW3KFmRWVZHaxU7z15Mn3h4nuXnyKNpNk6N00pSalsNyY6s1fbanTLM9o6orWytkix0DDktP+m66KEkvc+AmaVaLbQXi+XmqsF8FnrG1Dn2+JzuxbJET3Pzt6ei544qd7XTRLNpv1RV0vDO40Osrpb7jc5XMFsZFI2SZhB3cXN+3r3eOV1afp7ZdlRd335zu+m7MdF6ho7baYKVrZoBXCmMb8buf3k9cjxye9WTv8LFmF1pdo7fBo6vguTLs+ic6R0vaczpSC3JIJyM79fJZyOtrZUxao0zbNR3iXUls1NaYKCs/LTfKJsSQuxh3u9T06eKShF+5MF7xEr6Sy1OhLhRufPRUUHNEcYc+MFgzv3kZWpyS2slla8Ul/vd6fc9Ma2YyzVWHt57kYjT5G7SzqMHuTbKbtS4LVo0PiFNG69fJafUNXf46ZgZ8qnOcO35msOTlue9cs62ursyy/wCC0sUGvqeWeWKJjaeYl0jw0fD4lZwNKfJYcMyDuG1XPVTzDUOnWNfI5wD6sZAJJ7l2eOvkqRdcM4I7BrW/0FXX0TzFap4+2jmHZvLgCOUk7rnjajJoya3wpkii17ZpZXsjYybLnPcGge6epOyYneSypmwafuFsqqzV2l7jXxUcV2qZH01S4+52jXnAJ6YOB5dVcbTcot9gs2aFobRRVdw1VeqNsLIiKeGgqWvlmkPw422CPBFK2y0U6urg/iQoKUzRmcXh7zEHDmAwd8dceaxaUEZNb0vdZbNqCiukLsGmlD3ebOjh92VcUvcU6Fxc+b7DYnW61yZ+fa03GQtP9ywOUehK3lltjtXyW+CGkqChunBeqpKy4R2/tLtmKeX+TEuG8od5HcZ7lYcxoyVtJW+m0BRXO/3u626WqkpXU9FS0lQJHSOd3nHdsPQZWscfTTtgxfDSKnuWj9Tad+X0lNX1gjfB8okDGvx13Pp+sLljpxaNIejqX5lh1rbaurozLHbxGHRztLHuw44aT8XXuViuGRso6ddQ6r4d02lnXCloLtbqh0tMKl/Iydjs7Z7juR9yxH3R22EZK2UUHD3Td4kuFyoKi73On+TU9JSziXkbvlziPX9S77fSXJTD6nqIX8F9NU8c8TpGVk3NGHgvaMvwSOoXB/hoMjpepp28H9UU75omzPqYSyMvAc4e70HUpBexkXVGilcUYBUoIAQAgBAAOO4FEAypyAHoFEmmAO61YAbJZbBuB0AHoibqmQRAKy02y2NuAOg+5bjwhYgADlZSQsq5GNwCPNVOiFN2CSfFVuwIbLFFsMDKJfcCa3G4wEaQJZ8lu+KIRDQM7A58QsJFGBjwVpEZLPu4w3Hoq5OqAh3dDhZiq5BMuPL3fYFtybBEHOQQ058Qsqyjid2NQybs438jw7le3LXYOcEd42S/uQ3y6Xvh9fJhcrhY7pSVjmgTQUbmCF5Axt4BelSxTXKKYDW2pX6irYDHTCko6OIQ0sAOeVvifMrnkyqT4Br4AGdhv5LkZ5JZ8grz8lEd+qy0WwwMZ5W/91VNk5AYGxAx6Ii2S5lbZCJwT02U/MEgWgbNH3LVgp4HNlZp2WzOaSn0/BWyP1HT1tRTBoMcdK4Al4d0dn6OFuDSdksqa5v79S3+e5uZ2MRDY4If/dRtGGtSc9xSpDqKmZw3n0yaec1L64VIl27PlGNvHOyu5JUDW2bFc+bBNxyMbH1V3P4ADGOg+5FJoEQMbnB9QstW7HRUB28PsW9zFlMjJJ2WKYsbfTKvKFgeqEBUAgBACAEAIAQAgBACAEAIAQDaAQgFk9EAIAQAgBACAEAIAQAEBJ3RARb1QEjugBpA2wgE5QCCAFQCAk3ogIoAQAgGe5AQQEm9UBI7jdCsiGqGUw5cIVgiIgQoKgkPhQEUAIAQAgBAf//Z"

    static func copy(_ text: String) {
        if UserDefaults.standard.bool(forKey: clipboardSetting) {
            UIPasteboard.general.setItems([["public.utf8-plain-text": text]], options: [.localOnly: true, .expirationDate: Date().addingTimeInterval(60)])
        } else {
            UIPasteboard.general.string = text
        }
    }

    private typealias Row = ExtremePanelController.Row
    private typealias Group = ExtremePanelController.Group
    static let accent = UIColor(red: 0.79, green: 0.56, blue: 1, alpha: 1)

    static func make(account: Int64, openSaved: @escaping () -> Void, openSettings: @escaping () -> Void) -> UINavigationController {
        let page = ExtremePanelController(style: .insetGrouped)
        page.branded = true
        page.title = "EXTREME"
        let tests = Row("waveform.path.ecg", .systemTeal, "Test Mode", "Проверка E и E+CE на одном iPhone") { panel in
            let child = ExtremePanelController(style: .insetGrouped)
            child.title = "Test Mode"
            configureTests(child, account: account, openSaved: openSaved)
            panel.navigationController?.pushViewController(child, animated: true)
        }
        let profile = Row("person.crop.circle.fill", accent, "Мой профиль", "Подарки, юзернеймы и номера") { panel in
            let child = ExtremePanelController(style: .insetGrouped)
            child.title = "Мой профиль"
            configureProfile(child, account: account)
            panel.navigationController?.pushViewController(child, animated: true)
        }
        let wallpaper = Row("sparkles", .systemCyan, "Фон чатов", "Анимированные градиенты") { panel in
            let child = ExtremePanelController(style: .insetGrouped)
            child.title = "Фон чатов"
            configureBackground(child, account: account)
            panel.navigationController?.pushViewController(child, animated: true)
        }
        let keys = Row("key.fill", accent, "Keys", "Управление ключами чата") { panel in
            explain(panel, "Ключи чата", "Откройте личный чат → замок → Менеджер ключей. Там можно сверить отпечаток, экспортировать или отозвать ключ.")
        }
        let pair = Row("person.2.fill", accent, "Pairing", "Подключение собеседника") { panel in
            explain(panel, "Сопряжение", "В личном чате нажмите замок → Сопряжение. Обменяйтесь приглашением и ответом. Сверьте полный отпечаток по независимому каналу.")
        }
        let security = Row("checkmark.shield.fill", accent, "Security", "Код-пароль и Face ID в настройках Telegram") { panel in
            panel.finish(openSettings)
        }
        let backup = Row("arrow.counterclockwise", accent, "Backup", "Экспорт и восстановление ключей") { panel in
            explain(panel, "Резервная копия", "В нужном чате откройте замок → Менеджер ключей → Экспортировать или Импортировать .extremekey. Локальный ключ теста в Избранном хранится отдельно.")
        }
        let notice = Row("bell.fill", accent, "Notifications", "Отправить тестовое уведомление") { panel in
            let child = ExtremePanelController(style: .insetGrouped)
            child.title = "Уведомления"
            let send = Row("bell.badge.fill", accent, "Отправить себе через 5 секунд", "Демонстрационный шифротекст") { current in
                schedule(current)
            }
            let cancel = Row("xmark.circle", .systemRed, "Отменить тест") { current in
                UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: [notificationID])
                explain(current, "Готово", "Ожидающее тестовое уведомление отменено.")
            }
            child.groups = [Group("На этом iPhone", [send, cancel], note: "Проверяет локальный баннер iOS. Доставка уведомлений с серверов Telegram проверяется отдельно.")]
            panel.navigationController?.pushViewController(child, animated: true)
        }
        let clipboard = Row("doc.on.clipboard", accent, "Clipboard", "Срок хранения скопированных кодов") { panel in
            let child = ExtremePanelController(style: .insetGrouped)
            child.title = "Буфер обмена"
            configureClipboard(child)
            panel.navigationController?.pushViewController(child, animated: true)
        }
        page.groups = [Group("", [tests, profile, wallpaper]), Group("", [keys, pair, security]), Group("", [backup, notice, clipboard], note: "EXTREME   ·   Secure. Private. Yours.")]
        let nav = page.sheet(dark: true)
        nav.view.tintColor = accent
        return nav
    }

    private static func configureTests(_ page: ExtremePanelController, account: Int64, openSaved: @escaping () -> Void) {
        let options: [(ExtremeTestMode.Scope, String, String, String)] = [
            (.disabled, "lock.shield.fill", "Выключен", "Для E и E+CE нужна проверенная пара"),
            (.saved, "bookmark.fill", "Только Избранное", "Отправляйте себе без сопряжения"),
            (.personal, "person.2.fill", "Избранное и личные чаты", "Без пары собеседник увидит только шифротекст")
        ]
        let active = ExtremeTestMode.scope(account)
        let rows = options.map { option in
            Row(option.1, .systemTeal, option.2, option.3, selected: active == option.0) { panel in
                guard option.0 != ExtremeTestMode.scope(account) else { return }
                ExtremeTestMode.select(option.0, account: account)
                configureTests(panel, account: account, openSaved: openSaved)
            }
        }
        let saved = Row("paperplane.fill", accent, "Открыть Избранное", "Нажмите замок → E или E+CE → введите фразу") { current in
            current.finish(openSaved)
        }
        let local = Row("iphone", accent, "Тест пары без сети", "Приглашение, отпечатки, CE, E и E+CE в обе стороны") { current in
            current.navigationController?.pushViewController(ExtremeTestController(), animated: true)
        }
        page.groups = [
            Group("Отправка без проверенной пары", rows, note: "Действует до перезапуска приложения. Тестовые сообщения сможет прочитать только этот iPhone. В открытой проверенной паре используется обычный ключ чата."),
            Group("Проверить", [saved, local], note: "В обычном Telegram тест начинается с EXTREME1:TEST1:. После доставки режим снова станет N. Для следующего теста выберите замок ещё раз.")
        ]
    }

    private static func configureBackground(_ page: ExtremePanelController, account: Int64) {
        let current = ExtremeChatBackdrop.style(account)
        let rows = ExtremeChatBackdrop.Style.allCases.map { style in
            Row("circle.fill", style.colors.first ?? .secondaryLabel, style.title, selected: current == style) { panel in
                ExtremeChatBackdrop.select(style, account: account)
                configureBackground(panel, account: account)
            }
        }
        page.groups = [Group("Поверх обоев Telegram", rows, note: "Цвета плавно перемещаются в чатах этого аккаунта. При энергосбережении или уменьшении движения фон остаётся статичным.")]
    }

    private enum Field {
        case handles, numbers, edition
    }

    private static func configureProfile(_ page: ExtremePanelController, account: Int64) {
        let profile = ExtremeLocalProfile.load(account)
        let enabled = Row("eye.fill", accent, "Локальная витрина", profile.enabled ? "Включена" : "Выключена", selected: profile.enabled) { panel in
            var value = ExtremeLocalProfile.load(account)
            value.enabled.toggle()
            value.save(account)
            configureProfile(panel, account: account)
        }
        let handles = Row("at", accent, "Юзернеймы", profile.handles.isEmpty ? "Как в Telegram" : profile.handles.joined(separator: ", ")) { panel in
            edit(.handles, page: panel, account: account)
        }
        let numbers = Row("phone.fill", accent, "Номера", profile.numbers.isEmpty ? "Как в Telegram" : profile.numbers.joined(separator: ", ")) { panel in
            edit(.numbers, page: panel, account: account)
        }
        let edition = Row("number", accent, "Номер коллекции", "#\(profile.edition)") { panel in
            edit(.edition, page: panel, account: account)
        }
        let gifts = ExtremeLocalProfile.Gift.allCases.map { gift in
            Row(gift.symbol, gift.color, gift.name, selected: profile.gifts.contains(gift)) { panel in
                var value = ExtremeLocalProfile.load(account)
                if value.gifts.contains(gift) {
                    value.gifts.removeAll { $0 == gift }
                } else {
                    value.gifts.append(gift)
                    value.enabled = true
                }
                value.save(account)
                configureProfile(panel, account: account)
            }
        }
        let reset = Row("arrow.counterclockwise", .systemRed, "Сбросить витрину") { panel in
            let alert = UIAlertController(title: "Удалить локальное оформление?", message: "Данные аккаунта Telegram останутся без изменений.", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
            alert.addAction(UIAlertAction(title: "Сбросить", style: .destructive, handler: { [weak panel] _ in
                ExtremeLocalProfile().save(account)
                if let panel { configureProfile(panel, account: account) }
            }))
            panel.present(alert, animated: true)
        }
        page.groups = [
            Group("Только на этом устройстве", [enabled, handles, numbers], note: "Откройте Настройки → Мой профиль. Это оформление видите только вы. Редактор Telegram показывает настоящие данные."),
            Group("Коллекционные подарки · \(profile.gifts.count) из 6", [edition] + gifts, note: "Декоративные карточки в порядке выбора. Они не дают прав на NFT, имя или номер."),
            Group("", [reset])
        ]
    }

    private static func edit(_ field: Field, page: ExtremePanelController, account: Int64) {
        let profile = ExtremeLocalProfile.load(account)
        let title: String
        let help: String
        let initial: String
        switch field {
        case .handles:
            title = "Юзернеймы"
            help = "До трёх имён через запятую. Латиница, цифры и _. Очистите поле для сброса."
            initial = profile.handles.joined(separator: ", ")
        case .numbers:
            title = "Номера"
            help = "До трёх номеров через запятую, от 3 до 15 цифр в каждом. Очистите поле для сброса."
            initial = profile.numbers.joined(separator: ", ")
        case .edition:
            title = "Номер коллекции"
            help = "От 1 до 999999. Применяется ко всем карточкам."
            initial = String(profile.edition)
        }
        let alert = UIAlertController(title: title, message: help, preferredStyle: .alert)
        alert.addTextField { input in
            input.text = initial
            input.autocorrectionType = .no
            input.autocapitalizationType = .none
            input.keyboardType = field == .edition ? .numberPad : .asciiCapable
            input.clearButtonMode = .whileEditing
        }
        alert.addAction(UIAlertAction(title: "Отмена", style: .cancel))
        alert.addAction(UIAlertAction(title: "Сохранить", style: .default, handler: { [weak page, weak alert] _ in
            guard let page, let input = alert?.textFields?.first?.text else { return }
            var value = ExtremeLocalProfile.load(account)
            switch field {
            case .handles, .numbers:
                guard let entries = ExtremeLocalProfile.parse(input, phones: field == .numbers) else {
                    showInputError(page, help: help)
                    return
                }
                if field == .numbers { value.numbers = entries } else { value.handles = entries }
                if !entries.isEmpty { value.enabled = true }
            case .edition:
                guard let id = Int(input), (1...999999).contains(id) else {
                    showInputError(page, help: help)
                    return
                }
                value.edition = id
            }
            value.save(account)
            configureProfile(page, account: account)
        }))
        page.present(alert, animated: true)
    }

    private static func showInputError(_ page: ExtremePanelController, help: String) {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.4) { [weak page] in
            if let page { explain(page, "Проверьте ввод", help) }
        }
    }

    private static func configureClipboard(_ panel: ExtremePanelController) {
        let enabled = UserDefaults.standard.bool(forKey: clipboardSetting)
        let rows = [true, false].map { expire in
            Row(expire ? "timer" : "doc.on.clipboard", accent, expire ? "Удалять через минуту" : "Обычное копирование", selected: enabled == expire) { page in
                UserDefaults.standard.set(expire, forKey: clipboardSetting)
                configureClipboard(page)
            }
        }
        panel.groups = [Group("Коды и отпечатки EXTREME", rows, note: "Таймер действует только на новые копии из меню EXTREME и отключает их передачу на другие устройства.")]
    }

    private static func explain(_ page: UIViewController, _ title: String, _ detail: String) {
        guard page.viewIfLoaded?.window != nil, page.presentedViewController == nil else { return }
        let alert = UIAlertController(title: title, message: detail, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Понятно", style: .default))
        page.present(alert, animated: true)
    }

    private static func schedule(_ page: UIViewController) {
        let center = UNUserNotificationCenter.current()
        center.requestAuthorization(options: [.alert, .sound]) { [weak page] granted, error in
            DispatchQueue.main.async {
                guard let page, page.viewIfLoaded?.window != nil else { return }
                guard granted, error == nil else {
                    explain(page, "Уведомления недоступны", "Проверьте разрешение в настройках уведомлений iOS для EXTREME.")
                    return
                }
                let content = UNMutableNotificationContent()
                content.title = "🔒 EXTREME"
                content.subtitle = "Зашифрованное сообщение"
                content.body = "EXTREME1:7A9F2C…B84D91…\nДемонстрационный шифротекст"
                content.sound = .default
                let trigger = UNTimeIntervalNotificationTrigger(timeInterval: 5, repeats: false)
                center.add(UNNotificationRequest(identifier: notificationID, content: content, trigger: trigger)) { [weak page] failure in
                    DispatchQueue.main.async {
                        guard let page else { return }
                        if failure == nil {
                            explain(page, "Тест запланирован", "Через 5 секунд iOS покажет уведомление, если баннеры разрешены.")
                        } else {
                            explain(page, "Ошибка", "iOS не приняла запрос на уведомление.")
                        }
                    }
                }
            }
        }
    }
}

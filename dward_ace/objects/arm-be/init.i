# 1 "source/init.c"
 






 

# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdlib.h" 1 3
 

















 





# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/features.h" 1 3
 




















 



























































 



















 





 



 







 



















 









 





 

# 166 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/features.h" 3
































































 



 








 




 

# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/cdefs.h" 1 3
 




















 




 





 








 




# 71 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/cdefs.h" 3


 







 



# 103 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/cdefs.h" 3



 








 















 








 








 









 







# 250 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/features.h" 2 3


 








 





 

 








# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/gnu/stubs.h" 1 3
 

























# 278 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/features.h" 2 3




# 25 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdlib.h" 2 3


 





# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 1 3






 


# 19 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 


 





 


# 61 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 





 


















 





 

 

# 131 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 


































typedef unsigned int size_t;






















 




 





























 


























typedef long int wchar_t;

















# 283 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 

# 317 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




 





















# 33 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdlib.h" 2 3


 




 
typedef struct
  {
    int quot;			 
    int rem;			 
  } div_t;

 

typedef struct
  {
    long int quot;		 
    long int rem;		 
  } ldiv_t;




 
__extension__ typedef struct
  {
    long long int quot;		 
    long long int rem;		 
  } lldiv_t;




 



 





 

extern size_t __ctype_get_mb_cur_max  (void)    ;


 
extern double atof  (__const char *__nptr)    ;
 
extern int atoi  (__const char *__nptr)    ;
 
extern long int atol  (__const char *__nptr)    ;


 
__extension__ extern long long int atoll  (__const char *__nptr)    ;


 
extern double strtod  (__const char *__restrict __nptr,
			   char **__restrict __endptr)    ;


 
extern float strtof  (__const char *__restrict __nptr,
			  char **__restrict __endptr)    ;

extern long double  strtold  (__const char *__restrict __nptr,
				     char **__restrict __endptr)    ;


 
extern long int strtol  (__const char *__restrict __nptr,
			     char **__restrict __endptr, int __base)    ;
 
extern unsigned long int strtoul  (__const char *__restrict __nptr,
				       char **__restrict __endptr,
				       int __base)    ;


 
__extension__
extern long long int strtoq  (__const char *__restrict __nptr,
				  char **__restrict __endptr, int __base)    ;
 
__extension__
extern unsigned long long int strtouq  (__const char *__restrict __nptr,
					    char **__restrict __endptr,
					    int __base)    ;



 

 
__extension__
extern long long int strtoll  (__const char *__restrict __nptr,
				   char **__restrict __endptr, int __base)    ;
 
__extension__
extern unsigned long long int strtoull  (__const char *__restrict __nptr,
					     char **__restrict __endptr,
					     int __base)    ;




 










 

# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/xlocale.h" 1 3
 






















 



typedef struct __locale_struct
{
  struct locale_data *__locales[6];	 

   
  const unsigned short int *__ctype_b;
  const int *__ctype_tolower;
  const int *__ctype_toupper;
} *__locale_t;


# 157 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdlib.h" 2 3


 

extern long int __strtol_l  (__const char *__restrict __nptr,
				 char **__restrict __endptr, int __base,
				 __locale_t __loc)    ;

extern unsigned long int __strtoul_l  (__const char *__restrict __nptr,
					   char **__restrict __endptr,
					   int __base, __locale_t __loc)    ;

__extension__
extern long long int __strtoll_l  (__const char *__restrict __nptr,
				       char **__restrict __endptr, int __base,
				       __locale_t __loc)    ;

__extension__
extern unsigned long long int __strtoull_l  (__const char *__restrict
						 __nptr,
						 char **__restrict __endptr,
						 int __base,
						 __locale_t __loc)    ;

extern double __strtod_l  (__const char *__restrict __nptr,
			       char **__restrict __endptr, __locale_t __loc)    ;

extern float __strtof_l  (__const char *__restrict __nptr,
			      char **__restrict __endptr, __locale_t __loc)    ;

extern long double  __strtold_l  (__const char *__restrict __nptr,
					 char **__restrict __endptr,
					 __locale_t __loc)    ;



 


extern double __strtod_internal  (__const char *__restrict __nptr,
				      char **__restrict __endptr,
				      int __group)    ;
extern float __strtof_internal  (__const char *__restrict __nptr,
				     char **__restrict __endptr, int __group)    ;
extern long double  __strtold_internal  (__const char *
						__restrict __nptr,
						char **__restrict __endptr,
						int __group)    ;

extern long int __strtol_internal  (__const char *__restrict __nptr,
					char **__restrict __endptr,
					int __base, int __group)    ;



extern unsigned long int __strtoul_internal  (__const char *
						  __restrict __nptr,
						  char **__restrict __endptr,
						  int __base, int __group)    ;




__extension__
extern long long int __strtoll_internal  (__const char *__restrict __nptr,
					      char **__restrict __endptr,
					      int __base, int __group)    ;



__extension__
extern unsigned long long int __strtoull_internal  (__const char *
							__restrict __nptr,
							char **
							__restrict __endptr,
							int __base,
							int __group)    ;






 

extern __inline double
strtod (__const char *__restrict __nptr, char **__restrict __endptr)  
{
  return __strtod_internal (__nptr, __endptr, 0);
}
extern __inline long int
strtol (__const char *__restrict __nptr, char **__restrict __endptr,
	int __base)  
{
  return __strtol_internal (__nptr, __endptr, __base, 0);
}
extern __inline unsigned long int
strtoul (__const char *__restrict __nptr, char **__restrict __endptr,
	 int __base)  
{
  return __strtoul_internal (__nptr, __endptr, __base, 0);
}


extern __inline float
strtof (__const char *__restrict __nptr, char **__restrict __endptr)  
{
  return __strtof_internal (__nptr, __endptr, 0);
}
extern __inline long double 
strtold (__const char *__restrict __nptr, char **__restrict __endptr)  
{
  return __strtold_internal (__nptr, __endptr, 0);
}



__extension__ extern __inline long long int
strtoq (__const char *__restrict __nptr, char **__restrict __endptr,
	int __base)  
{
  return __strtoll_internal (__nptr, __endptr, __base, 0);
}
__extension__ extern __inline unsigned long long int
strtouq (__const char *__restrict __nptr, char **__restrict __endptr,
	 int __base)  
{
  return __strtoull_internal (__nptr, __endptr, __base, 0);
}



__extension__ extern __inline long long int
strtoll (__const char *__restrict __nptr, char **__restrict __endptr,
	 int __base)  
{
  return __strtoll_internal (__nptr, __endptr, __base, 0);
}
__extension__ extern __inline unsigned long long int
strtoull (__const char * __restrict __nptr, char **__restrict __endptr,
	  int __base)  
{
  return __strtoull_internal (__nptr, __endptr, __base, 0);
}


extern __inline double
atof (__const char *__nptr)  
{
  return strtod (__nptr, (char **) ((void *)0) );
}
extern __inline int
atoi (__const char *__nptr)  
{
  return (int) strtol (__nptr, (char **) ((void *)0) , 10);
}
extern __inline long int
atol (__const char *__nptr)  
{
  return strtol (__nptr, (char **) ((void *)0) , 10);
}


__extension__ extern __inline long long int
atoll (__const char *__nptr)  
{
  return strtoll (__nptr, (char **) ((void *)0) , 10);
}





 


extern char *l64a  (long int __n)    ;

 
extern long int a64l  (__const char *__s)    ;


# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/types.h" 1 3
 

















 








 

# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/types.h" 1 3
 

















 









# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 1 3






 


# 19 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 


 





 


# 61 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 





 


















 





 

 

# 131 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 


# 188 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3





 




 

# 271 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


# 283 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 

# 317 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




 





















# 29 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/types.h" 2 3


 
typedef unsigned char __u_char;
typedef unsigned short __u_short;
typedef unsigned int __u_int;
typedef unsigned long __u_long;

__extension__ typedef unsigned long long int __u_quad_t;
__extension__ typedef long long int __quad_t;
# 48 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/types.h" 3

typedef signed char __int8_t;
typedef unsigned char __uint8_t;
typedef signed short int __int16_t;
typedef unsigned short int __uint16_t;
typedef signed int __int32_t;
typedef unsigned int __uint32_t;

__extension__ typedef signed long long int __int64_t;
__extension__ typedef unsigned long long int __uint64_t;

typedef __quad_t *__qaddr_t;

typedef __u_quad_t __dev_t;		 
typedef __u_int __uid_t;		 
typedef __u_int __gid_t;		 
typedef __u_long __ino_t;		 
typedef __u_int __mode_t;		 
typedef __u_int __nlink_t; 		 
typedef long int __off_t;		 
typedef __quad_t __loff_t;		 
typedef int __pid_t;			 
typedef int __ssize_t;			 
typedef __u_long __rlim_t;		 
typedef __u_quad_t __rlim64_t;		 
typedef __u_int __id_t;			 

typedef struct
  {
    int __val[2];
  } __fsid_t;				 

 
typedef int __daddr_t;			 
typedef char *__caddr_t;
typedef long int __time_t;
typedef long int __swblk_t;		 

typedef long int __clock_t;

 
typedef unsigned long int __fd_mask;

 


 




 
typedef struct
  {
     


    __fd_mask fds_bits[1024  / (8 * sizeof (__fd_mask)) ];





  } __fd_set;


typedef int __key_t;

 
typedef unsigned short int __ipc_pid_t;


 

 
typedef long int __blkcnt_t;
typedef __quad_t __blkcnt64_t;

 
typedef __u_long __fsblkcnt_t;
typedef __u_quad_t __fsblkcnt64_t;

 
typedef __u_long __fsfilcnt_t;
typedef __u_quad_t __fsfilcnt64_t;

 
typedef __u_long __ino64_t;

 
typedef __loff_t __off64_t;

 
typedef long int __t_scalar_t;
typedef unsigned long int __t_uscalar_t;

 
typedef int __intptr_t;


 

# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/pthreadtypes.h" 1 3
 
 
 
 
 
 
 
 
 
 
 
 
 









# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/sched.h" 1 3
 



















# 62 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/sched.h" 3





 
struct __sched_param
  {
    int sched_priority;
  };


# 23 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/pthreadtypes.h" 2 3


 
struct _pthread_fastlock
{
  long int __status;             
  int __spinlock;                
};


 
typedef struct _pthread_descr_struct *_pthread_descr;




 
typedef struct
{
  int __detachstate;
  int __schedpolicy;
  struct __sched_param __schedparam;
  int __inheritsched;
  int __scope;
  size_t __guardsize;
  int __stackaddr_set;
  void *__stackaddr;
  size_t __stacksize;
} pthread_attr_t;


 
typedef struct
{
  struct _pthread_fastlock __c_lock;  
  _pthread_descr __c_waiting;         
} pthread_cond_t;


 
typedef struct
{
  int __dummy;
} pthread_condattr_t;

 
typedef unsigned int pthread_key_t;


 
 

typedef struct
{
  int __m_reserved;                
  int __m_count;                   
  _pthread_descr __m_owner;        
  int __m_kind;                    
  struct _pthread_fastlock __m_lock;  
} pthread_mutex_t;


 
typedef struct
{
  int __mutexkind;
} pthread_mutexattr_t;


 
typedef int pthread_once_t;



 
typedef struct _pthread_rwlock_t
{
  struct _pthread_fastlock __rw_lock;  
  int __rw_readers;                    
  _pthread_descr __rw_writer;          
  _pthread_descr __rw_read_waiting;    
  _pthread_descr __rw_write_waiting;   
  int __rw_kind;                       
  int __rw_pshared;                    
} pthread_rwlock_t;


 
typedef struct
{
  int __lockkind;
  int __pshared;
} pthread_rwlockattr_t;



 
typedef unsigned long int pthread_t;


# 150 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/types.h" 2 3




# 30 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/types.h" 2 3



typedef __u_char u_char;
typedef __u_short u_short;
typedef __u_int u_int;
typedef __u_long u_long;
typedef __quad_t quad_t;
typedef __u_quad_t u_quad_t;
typedef __fsid_t fsid_t;


typedef __loff_t loff_t;



typedef __ino_t ino_t;






typedef __ino64_t ino64_t;




typedef __dev_t dev_t;




typedef __gid_t gid_t;




typedef __mode_t mode_t;




typedef __nlink_t nlink_t;




typedef __uid_t uid_t;





typedef __off_t off_t;






typedef __off64_t off64_t;




typedef __pid_t pid_t;




typedef __id_t id_t;



typedef __ssize_t ssize_t;




typedef __daddr_t daddr_t;
typedef __caddr_t caddr_t;



typedef __key_t key_t;






# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 1 3
 

















 














# 51 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 3








 
typedef __clock_t clock_t;









 
typedef __time_t time_t;





# 89 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 3




# 279 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 3



# 122 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/types.h" 2 3



# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 1 3






 


# 19 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 


 





 


# 61 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 





 


















 





 

 

# 131 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 


# 188 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3





 




 

# 271 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


# 283 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 

# 317 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




 





















# 125 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/types.h" 2 3



 
typedef unsigned long int ulong;
typedef unsigned short int ushort;
typedef unsigned int uint;


 

# 159 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/types.h" 3


 







typedef int int8_t __attribute__ ((__mode__ (  __QI__ ))) ;
typedef int int16_t __attribute__ ((__mode__ (  __HI__ ))) ;
typedef int int32_t __attribute__ ((__mode__ (  __SI__ ))) ;
typedef int int64_t __attribute__ ((__mode__ (  __DI__ ))) ;


typedef unsigned int u_int8_t __attribute__ ((__mode__ (  __QI__ ))) ;
typedef unsigned int u_int16_t __attribute__ ((__mode__ (  __HI__ ))) ;
typedef unsigned int u_int32_t __attribute__ ((__mode__ (  __SI__ ))) ;
typedef unsigned int u_int64_t __attribute__ ((__mode__ (  __DI__ ))) ;

typedef int register_t __attribute__ ((__mode__ (__word__)));


 






 
# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/endian.h" 1 3
 






















 









 
# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/endian.h" 1 3
 











# 35 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/endian.h" 2 3


 













# 191 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/types.h" 2 3


 
# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/select.h" 1 3
 


















 






 


 
# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/select.h" 1 3
 






















 











# 31 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/select.h" 2 3


 
# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/sigset.h" 1 3
 





















typedef int __sig_atomic_t;

 


typedef struct
  {
    unsigned long int __val[(1024 / (8 * sizeof (unsigned long int))) ];
  } __sigset_t;




 





# 125 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/sigset.h" 3

# 34 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/select.h" 2 3


 

# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 1 3
 

















 














# 51 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 3



# 62 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 3



# 73 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 3








 

struct timespec
  {
    long int tv_sec;		 
    long int tv_nsec;		 
  };





# 279 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/time.h" 3



# 38 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/select.h" 2 3


 

 



struct timeval;

typedef __fd_mask fd_mask;

 
typedef __fd_set fd_set;

 



 




 






 




extern int __select  (int __nfds, __fd_set *__readfds,
			  __fd_set *__writefds, __fd_set *__exceptfds,
			  struct timeval *__timeout)    ;
extern int select  (int __nfds, __fd_set *__readfds,
			__fd_set *__writefds, __fd_set *__exceptfds,
			struct timeval *__timeout)    ;


 

 


extern int pselect  (int __nfds, __fd_set *__readfds,
			 __fd_set *__writefds, __fd_set *__exceptfds,
			 const struct timespec *__timeout,
			 const __sigset_t *__sigmask)    ;


 


# 194 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/types.h" 2 3


 
# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/sysmacros.h" 1 3
 





















 








# 47 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/sysmacros.h" 3



# 197 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/sys/types.h" 2 3




 

typedef __blkcnt_t blkcnt_t;	  
typedef __fsblkcnt_t fsblkcnt_t;  
typedef __fsfilcnt_t fsfilcnt_t;  







typedef __blkcnt64_t blkcnt64_t;      
typedef __fsblkcnt64_t fsblkcnt64_t;  
typedef __fsfilcnt64_t fsfilcnt64_t;  


 


# 339 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdlib.h" 2 3


 



 
extern int32_t random  (void)    ;

 
extern void srandom  (unsigned int __seed)    ;

 



extern void *  initstate  (unsigned int __seed, void *  __statebuf,
			       size_t __statelen)    ;

 

extern void *  setstate  (void *  __statebuf)    ;



 



struct random_data
  {
    int32_t *fptr;		 
    int32_t *rptr;		 
    int32_t *state;		 
    int rand_type;		 
    int rand_deg;		 
    int rand_sep;		 
    int32_t *end_ptr;		 
  };

extern int random_r  (struct random_data *__restrict __buf,
			  int32_t *__restrict __result)    ;

extern int srandom_r  (unsigned int __seed, struct random_data *__buf)    ;

extern int initstate_r  (unsigned int __seed,
			     void *  __restrict __statebuf,
			     size_t __statelen,
			     struct random_data *__restrict __buf)    ;

extern int setstate_r  (void *  __restrict __statebuf,
			    struct random_data *__restrict __buf)    ;




 
extern int rand  (void)    ;
 
extern void srand  (unsigned int __seed)    ;


 
extern int rand_r  (unsigned int *__seed)    ;




 

 
extern double drand48  (void)    ;
extern double erand48  (unsigned short int __xsubi[3])    ;

 
extern long int lrand48  (void)    ;
extern long int nrand48  (unsigned short int __xsubi[3])    ;

 
extern long int mrand48  (void)    ;
extern long int jrand48  (unsigned short int __xsubi[3])    ;

 
extern void srand48  (long int __seedval)    ;
extern unsigned short int *seed48  (unsigned short int __seed16v[3])    ;
extern void lcong48  (unsigned short int __param[7])    ;

 
struct drand48_data
  {
    unsigned short int x[3];	 
    unsigned short int a[3];	 
    unsigned short int c;	 
    unsigned short int old_x[3];  
    int init;			 
  };


 
extern int drand48_r  (struct drand48_data *__restrict __buffer,
			   double *__restrict __result)    ;
extern int erand48_r  (unsigned short int __xsubi[3],
			   struct drand48_data *__restrict __buffer,
			   double *__restrict __result)    ;

 
extern int lrand48_r  (struct drand48_data *__restrict __buffer,
			   long int *__restrict __result)    ;
extern int nrand48_r  (unsigned short int __xsubi[3],
			   struct drand48_data *__restrict __buffer,
			   long int *__restrict __result)    ;

 
extern int mrand48_r  (struct drand48_data *__restrict __buffer,
			   long int *__restrict __result)    ;
extern int jrand48_r  (unsigned short int __xsubi[3],
			   struct drand48_data *__restrict __buffer,
			   long int *__restrict __result)    ;

 
extern int srand48_r  (long int __seedval, struct drand48_data *__buffer)    ;

extern int seed48_r  (unsigned short int __seed16v[3],
			  struct drand48_data *__buffer)    ;

extern int lcong48_r  (unsigned short int __param[7],
			   struct drand48_data *__buffer)    ;







 
extern void *  malloc  (size_t __size)    ;
 
extern void *  calloc  (size_t __nmemb, size_t __size)    ;



 

extern void *  realloc  (void *  __ptr, size_t __size)    ;
 
extern void free  (void *  __ptr)    ;


 
extern void cfree  (void *  __ptr)    ;



# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/alloca.h" 1 3
 























# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 1 3






 


# 19 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 


 





 


# 61 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 





 


















 





 

 

# 131 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 


# 188 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3





 




 

# 271 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


# 283 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 

# 317 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




 





















# 25 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/alloca.h" 2 3


 

 


 
extern void *  alloca  (size_t __size)    ;





 


# 492 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdlib.h" 2 3




 
extern void *  valloc  (size_t __size)    ;



 
extern void abort  (void)     __attribute__ ((__noreturn__));


 
extern int atexit  (void (*__func) (void))    ;


 

extern int __on_exit  (void (*__func) (int __status, void *  __arg),
			   void *  __arg)    ;
extern int on_exit  (void (*__func) (int __status, void *  __arg),
			 void *  __arg)    ;


 


extern void exit  (int __status)     __attribute__ ((__noreturn__));


 

extern void _Exit  (int __status)     __attribute__ ((__noreturn__));



 
extern char *getenv  (__const char *__name)    ;

 

extern char *__secure_getenv  (__const char *__name)    ;


 
 

extern int putenv  (char *__string)    ;



 

extern int setenv  (__const char *__name, __const char *__value,
			int __replace)    ;

 
extern void unsetenv  (__const char *__name)    ;



 


extern int clearenv  (void)    ;




 



extern char *mktemp  (char *__template)    ;

 




extern int mkstemp  (char *__template)    ;



 
extern int system  (__const char *__command)    ;



 


extern char *canonicalize_file_name  (__const char *__name)    ;



 





extern char *realpath  (__const char *__restrict __name,
			    char *__restrict __resolved)    ;



 


typedef int (*__compar_fn_t)  (__const void * , __const void * )  ;


typedef __compar_fn_t comparison_fn_t;



 

extern void *  bsearch  (__const void *  __key, __const void *  __base,
			       size_t __nmemb, size_t __size,
			       __compar_fn_t __compar)  ;

 

extern void qsort  (void *  __base, size_t __nmemb, size_t __size,
			  __compar_fn_t __compar)  ;


 
extern int abs  (int __x)     __attribute__ ((__const__));
extern long int labs  (long int __x)     __attribute__ ((__const__));

__extension__ extern long long int llabs  (long long int __x)    
     __attribute__ ((__const__));



 

 
extern div_t div  (int __numer, int __denom)     __attribute__ ((__const__));
extern ldiv_t ldiv  (long int __numer, long int __denom)    
     __attribute__ ((__const__));

__extension__ extern lldiv_t lldiv  (long long int __numer,
					 long long int __denom)    
     __attribute__ ((__const__));




 


 


extern char *ecvt  (double __value, int __ndigit, int *__restrict __decpt,
			int *__restrict __sign)    ;

 


extern char *fcvt  (double __value, int __ndigit, int *__restrict __decpt,
			int *__restrict __sign)    ;

 


extern char *gcvt  (double __value, int __ndigit, char *__buf)    ;

 
extern char *qecvt  (long double  __value, int __ndigit,
			 int *__restrict __decpt, int *__restrict __sign)    ;
extern char *qfcvt  (long double  __value, int __ndigit,
			 int *__restrict __decpt, int *__restrict __sign)    ;
extern char *qgcvt  (long double  __value, int __ndigit, char *__buf)    ;



 

extern int ecvt_r  (double __value, int __ndigit, int *__restrict __decpt,
			int *__restrict __sign, char *__restrict __buf,
			size_t __len)    ;
extern int fcvt_r  (double __value, int __ndigit, int *__restrict __decpt,
			int *__restrict __sign, char *__restrict __buf,
			size_t __len)    ;

extern int qecvt_r  (long double  __value, int __ndigit,
			 int *__restrict __decpt, int *__restrict __sign,
			 char *__restrict __buf, size_t __len)    ;
extern int qfcvt_r  (long double  __value, int __ndigit,
			 int *__restrict __decpt, int *__restrict __sign,
			 char *__restrict __buf, size_t __len)    ;




 

extern int mblen  (__const char *__s, size_t __n)    ;
 

extern int mbtowc  (wchar_t *__restrict __pwc,
			__const char *__restrict __s, size_t __n)    ;
 

extern int wctomb  (char *__s, wchar_t __wchar)    ;


 
extern size_t mbstowcs  (wchar_t *__restrict  __pwcs,
			     __const char *__restrict __s, size_t __n)    ;
 
extern size_t wcstombs  (char *__restrict __s,
			     __const wchar_t *__restrict __pwcs, size_t __n)    ;



 



extern int rpmatch  (__const char *__response)    ;




 





extern int getsubopt  (char **__restrict __optionp,
			   __const char *__const *__restrict __tokens,
			   char **__restrict __valuep)    ;





 
extern void setkey  (__const char *__key)    ;

 

 


 
extern int grantpt  (int __fd)    ;

 

extern int unlockpt  (int __fd)    ;

 


extern char *ptsname  (int __fd)    ;



 


extern int ptsname_r  (int __fd, char *__buf, size_t __buflen)    ;

 
extern int getpt  (void)    ;





 


# 10 "source/init.c" 2

# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/string.h" 1 3
 

















 








 

 


# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 1 3






 


# 19 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 


 





 


# 61 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 





 


















 





 

 

# 131 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 


# 188 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3





 




 

# 271 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


# 283 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 

# 317 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




 





















# 33 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/string.h" 2 3



 
extern void *  memcpy  (void *  __restrict __dest,
			    __const void *  __restrict __src, size_t __n)    ;
 

extern void *  memmove  (void *  __dest, __const void *  __src,
			     size_t __n)    ;

 



extern void *  memccpy  (void *  __dest, __const void *  __src,
			     int __c, size_t __n)    ;



 
extern void *  memset  (void *  __s, int __c, size_t __n)    ;

 
extern int memcmp  (__const void *  __s1, __const void *  __s2,
			size_t __n)    ;

 
extern void *  memchr  (__const void *  __s, int __c, size_t __n)    ;


 

extern void *  rawmemchr  (__const void *  __s, int __c)    ;



 
extern char *strcpy  (char *__restrict __dest,
			  __const char *__restrict __src)    ;
 
extern char *strncpy  (char *__restrict __dest,
			   __const char *__restrict __src, size_t __n)    ;

 
extern char *strcat  (char *__restrict __dest,
			  __const char *__restrict __src)    ;
 
extern char *strncat  (char *__restrict __dest,
			   __const char *__restrict __src, size_t __n)    ;

 
extern int strcmp  (__const char *__s1, __const char *__s2)    ;
 
extern int strncmp  (__const char *__s1, __const char *__s2, size_t __n)    ;

 
extern int strcoll  (__const char *__s1, __const char *__s2)    ;
 
extern size_t strxfrm  (char *__restrict __dest,
			    __const char *__restrict __src, size_t __n)    ;


 




 
extern int __strcoll_l  (__const char *__s1, __const char *__s2,
			     __locale_t __l)    ;
 
extern size_t __strxfrm_l  (char *__dest, __const char *__src, size_t __n,
				__locale_t __l)    ;



 
extern char *__strdup  (__const char *__s)    ;
extern char *strdup  (__const char *__s)    ;


 



extern char *strndup  (__const char *__string, size_t __n)    ;



 









 

# 143 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/string.h" 3


 
extern char *strchr  (__const char *__s, int __c)    ;
 
extern char *strrchr  (__const char *__s, int __c)    ;


 

extern char *strchrnul  (__const char *__s, int __c)    ;


 

extern size_t strcspn  (__const char *__s, __const char *__reject)    ;
 

extern size_t strspn  (__const char *__s, __const char *__accept)    ;
 
extern char *strpbrk  (__const char *__s, __const char *__accept)    ;
 
extern char *strstr  (__const char *__haystack, __const char *__needle)    ;


 
extern char *__strcasestr  (__const char *__haystack,
				__const char *__needle)    ;
extern char *strcasestr  (__const char *__haystack,
			      __const char *__needle)    ;


 
extern char *strtok  (char *__restrict __s,
			  __const char *__restrict __delim)    ;

 

extern char *__strtok_r  (char *__restrict __s,
			      __const char *__restrict __delim,
			      char **__restrict __save_ptr)    ;

extern char *strtok_r  (char *__restrict __s,
			    __const char *__restrict __delim,
			    char **__restrict __save_ptr)    ;



 


extern void *  memmem  (__const void *  __haystack, size_t __haystacklen,
			    __const void *  __needle, size_t __needlelen)    ;

 

extern void *  __mempcpy  (void *  __restrict __dest,
			       __const void *  __restrict __src, size_t __n)    ;
extern void *  mempcpy  (void *  __restrict __dest,
			     __const void *  __restrict __src, size_t __n)    ;



 
extern size_t strlen  (__const char *__s)    ;


 

extern size_t strnlen  (__const char *__string, size_t __maxlen)    ;



 
extern char *strerror  (int __errnum)    ;

 

extern char *__strerror_r  (int __errnum, char *__buf, size_t __buflen)    ;
extern char *strerror_r  (int __errnum, char *__buf, size_t __buflen)    ;


 

extern void __bzero  (void *  __s, size_t __n)    ;


 
extern void bcopy  (__const void *  __src, void *  __dest, size_t __n)    ;

 
extern void bzero  (void *  __s, size_t __n)    ;

 
extern int bcmp  (__const void *  __s1, __const void *  __s2, size_t __n)    ;

 
extern char *index  (__const char *__s, int __c)    ;

 
extern char *rindex  (__const char *__s, int __c)    ;

 

extern int __ffs  (int __i)     __attribute__ ((const));
extern int ffs  (int __i)     __attribute__ ((const));

 


extern int ffsl  (long int __l)     __attribute__ ((const));

__extension__ extern int ffsll  (long long int __ll)    
     __attribute__ ((const));



 
extern int __strcasecmp  (__const char *__s1, __const char *__s2)    ;
extern int strcasecmp  (__const char *__s1, __const char *__s2)    ;

 
extern int strncasecmp  (__const char *__s1, __const char *__s2,
			     size_t __n)    ;



 

extern int __strcasecmp_l  (__const char *__s1, __const char *__s2,
				__locale_t __loc)    ;

extern int __strncasecmp_l  (__const char *__s1, __const char *__s2,
				 size_t __n, __locale_t __loc)    ;



 

extern char *strsep  (char **__restrict __stringp,
			  __const char *__restrict __delim)    ;



 
extern int strverscmp  (__const char *__s1, __const char *__s2)    ;

 
extern char *strsignal  (int __sig)    ;

 
extern char *__stpcpy  (char *__restrict __dest,
			    __const char *__restrict __src)    ;
extern char *stpcpy  (char *__restrict __dest,
			  __const char *__restrict __src)    ;

 

extern char *__stpncpy  (char *__restrict __dest,
			     __const char *__restrict __src, size_t __n)    ;
extern char *stpncpy  (char *__restrict __dest,
			   __const char *__restrict __src, size_t __n)    ;

 
extern char *strfry  (char *__string)    ;

 
extern void *  memfrob  (void *  __s, size_t __n)    ;


 



extern char *basename  (__const char *__filename)    ;






 

















 
# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string.h" 1 3
 






















 







# 343 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/string.h" 2 3


 
# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 1 3
 

























 






















# 74 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3

 




typedef struct { unsigned char __arr[ 2 ]; }	__STRING2_COPY_ARR2  __attribute__ ((packed)) ;
typedef struct { unsigned char __arr[ 3 ]; }	__STRING2_COPY_ARR3  __attribute__ ((packed)) ;
typedef struct { unsigned char __arr[ 4 ]; }	__STRING2_COPY_ARR4  __attribute__ ((packed)) ;
typedef struct { unsigned char __arr[ 5 ]; }	__STRING2_COPY_ARR5  __attribute__ ((packed)) ;
typedef struct { unsigned char __arr[ 6 ]; }	__STRING2_COPY_ARR6  __attribute__ ((packed)) ;
typedef struct { unsigned char __arr[ 7 ]; }	__STRING2_COPY_ARR7  __attribute__ ((packed)) ;
typedef struct { unsigned char __arr[ 8 ]; }	__STRING2_COPY_ARR8  __attribute__ ((packed)) ;



 





 

# 180 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3







 









 


# 366 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3




 

extern void *  __rawmemchr (const void *  __s, int __c);







 
# 532 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3



 

# 696 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3




 

# 712 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3











 

# 733 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3











 


# 766 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3


# 793 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3


# 815 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3


# 840 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3



 











 



# 872 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3

extern __inline  size_t __strcspn_c1 (__const char *__s, char __reject);
extern __inline  size_t
__strcspn_c1 (__const char *__s, char __reject)
{
  register size_t __result = 0;
  while (__s[__result] != '\0' && __s[__result] != __reject)
    ++__result;
  return __result;
}

extern __inline  size_t __strcspn_c2 (__const char *__s, char __reject1,
				     char __reject2);
extern __inline  size_t
__strcspn_c2 (__const char *__s, char __reject1, char __reject2)
{
  register size_t __result = 0;
  while (__s[__result] != '\0' && __s[__result] != __reject1
	 && __s[__result] != __reject2)
    ++__result;
  return __result;
}

extern __inline  size_t __strcspn_c3 (__const char *__s, char __reject1,
				     char __reject2, char __reject3);
extern __inline  size_t
__strcspn_c3 (__const char *__s, char __reject1, char __reject2,
	      char __reject3)
{
  register size_t __result = 0;
  while (__s[__result] != '\0' && __s[__result] != __reject1
	 && __s[__result] != __reject2 && __s[__result] != __reject3)
    ++__result;
  return __result;
}



 



# 927 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3

extern __inline  size_t __strspn_c1 (__const char *__s, char __accept);
extern __inline  size_t
__strspn_c1 (__const char *__s, char __accept)
{
  register size_t __result = 0;
   
  while (__s[__result] == __accept)
    ++__result;
  return __result;
}

extern __inline  size_t __strspn_c2 (__const char *__s, char __accept1,
				    char __accept2);
extern __inline  size_t
__strspn_c2 (__const char *__s, char __accept1, char __accept2)
{
  register size_t __result = 0;
   
  while (__s[__result] == __accept1 || __s[__result] == __accept2)
    ++__result;
  return __result;
}

extern __inline  size_t __strspn_c3 (__const char *__s, char __accept1,
				    char __accept2, char __accept3);
extern __inline  size_t
__strspn_c3 (__const char *__s, char __accept1, char __accept2, char __accept3)
{
  register size_t __result = 0;
   
  while (__s[__result] == __accept1 || __s[__result] == __accept2
	 || __s[__result] == __accept3)
    ++__result;
  return __result;
}



 


# 982 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3

extern __inline  char *__strpbrk_c2 (__const char *__s, char __accept1,
				     char __accept2);
extern __inline  char *
__strpbrk_c2 (__const char *__s, char __accept1, char __accept2)
{
   
  while (*__s != '\0' && *__s != __accept1 && *__s != __accept2)
    ++__s;
  return *__s == '\0' ? ((void *)0)  : (char *) (size_t) __s;
}

extern __inline  char *__strpbrk_c3 (__const char *__s, char __accept1,
				     char __accept2, char __accept3);
extern __inline  char *
__strpbrk_c3 (__const char *__s, char __accept1, char __accept2,
	      char __accept3)
{
   
  while (*__s != '\0' && *__s != __accept1 && *__s != __accept2
	 && *__s != __accept3)
    ++__s;
  return *__s == '\0' ? ((void *)0)  : (char *) (size_t) __s;
}



 


# 1020 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3





extern __inline  size_t
strnlen (__const char *__string, size_t __maxlen)
{
  __const char *__end = (__const char *) memchr (__string, '\0', __maxlen);
  return __end ? (size_t) (__end - __string) : __maxlen;
}













extern __inline  char *__strtok_r_1c (char *__s, char __sep, char **__nextp);
extern __inline  char *
__strtok_r_1c (char *__s, char __sep, char **__nextp)
{
  char *__result;
  if (__s == ((void *)0) )
    __s = *__nextp;
  while (*__s == __sep)
    ++__s;
  if (*__s == '\0')
    __result = ((void *)0) ;
  else
    {
      __result = __s;
      while (*__s != '\0' && *__s != __sep)
	++__s;
      if (*__s == '\0')
	*__nextp = __s;
      else
	{
	  *__s = '\0';
	  *__nextp = __s + 1;
	}
    }
  return __result;
}









# 1093 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3

extern __inline  char *__strsep_1c (char **__s, char __reject);
extern __inline  char *
__strsep_1c (char **__s, char __reject)
{
  register char *__retval = *__s;
  if (__retval == ((void *)0) )
    return *__s = ((void *)0) ;
  if (*__retval == __reject)
    *(*__s)++ = '\0';
  else
    if ((*__s = (__extension__ (__builtin_constant_p (  __reject ) && (  __reject ) == '\0'	? (char *) __rawmemchr ( __retval ,   __reject )	: strchr ( __retval ,   __reject ))) ) != ((void *)0) )
      *(*__s)++ = '\0';
    else
      *__s = ((void *)0) ;
  return __retval;
}

extern __inline  char *__strsep_2c (char **__s, char __reject1, char __reject2);
extern __inline  char *
__strsep_2c (char **__s, char __reject1, char __reject2)
{
  register char *__retval = *__s;
  if (__retval == ((void *)0) )
    return *__s = ((void *)0) ;
  if (*__retval == __reject1 || *__retval == __reject2)
    *(*__s)++ = '\0';
  else
    {
      register char *__cp = __retval;
      while (*__cp != '\0' && *__cp != __reject1 && *__cp != __reject2)
	++__cp;
      if (*__cp != '\0')
	{
	  *__s = __cp;
	  *(*__s)++ = '\0';
	}
      else
	*__s = ((void *)0) ;
    }
  return __retval;
}

extern __inline  char *__strsep_3c (char **__s, char __reject1, char __reject2,
				   char __reject3);
extern __inline  char *
__strsep_3c (char **__s, char __reject1, char __reject2, char __reject3)
{
  register char *__retval = *__s;
  if (__retval == ((void *)0) )
    return *__s = ((void *)0) ;
  if (*__retval == __reject1 || *__retval == __reject2
      || *__retval == __reject3)
    *(*__s)++ = '\0';
  else
    {
      register char *__cp = __retval;
      while (*__cp != '\0' && *__cp != __reject1 && *__cp != __reject2
	     && *__cp != __reject3)
	++__cp;
      if (*__cp != '\0')
	{
	  *__s = __cp;
	  *(*__s)++ = '\0';
	}
      else
	*__s = ((void *)0) ;
    }
  return __retval;
}

extern __inline  char *__strsep_g (char **__s, __const char *__reject);
extern __inline  char *
__strsep_g (char **__s, __const char *__reject)
{
  register char *__retval = *__s;
  if (__retval == ((void *)0) )
    return ((void *)0) ;
  if ((*__s = __extension__	({ char __a0, __a1, __a2;	(__builtin_constant_p (  __reject ) && ((size_t)(const void *)((   __reject  ) + 1) - (size_t)(const void *)(   __reject  ) == 1) 	? ((__a0 = ((__const char  *) (  __reject ))[0], __a0 == '\0')	? ((void *)0) 	: ((__a1 = ((__const char *) (  __reject ))[1], __a1 == '\0')	? (__extension__ (__builtin_constant_p (  __a0 ) && (  __a0 ) == '\0'	? (char *) __rawmemchr (  __retval  ,   __a0 )	: strchr (  __retval  ,   __a0 ))) 	: ((__a2 = ((__const char *) (  __reject ))[2], __a2 == '\0')	? __strpbrk_c2 ( __retval , __a0, __a1)	: (((__const char *) (  __reject ))[3] == '\0'	? __strpbrk_c3 ( __retval , __a0, __a1, __a2)	: strpbrk ( __retval ,   __reject )))))	: strpbrk ( __retval ,   __reject )); }) ) != ((void *)0) )
    *(*__s)++ = '\0';
  return __retval;
}





 












# 1202 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/string2.h" 3













# 346 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/string.h" 2 3




 


# 11 "source/init.c" 2


 

# 1 "include/DwardMicroAce.h" 1
 




 

 







# 1 "/opt/ixasdk/include/ix/asl.h" 1



 







 


































































































































































































































































































































































































































































































































































































































# 1 "/opt/ixasdk/include/ix/asl/types.h" 1



 















 












 












 





typedef unsigned char		ix_8bit;
typedef unsigned short		ix_16bit;
typedef unsigned long		ix_32bit;
typedef unsigned long long	ix_48bit;
typedef unsigned long long	ix_64bit;

typedef int                     ix_error_group;
typedef int                     ix_error_level;

typedef volatile int            ix_atomic;
typedef volatile int            ix_sema;
typedef volatile int            ix_spin;

typedef int                     ix_arena;
typedef int                     ix_buffer;
typedef int			ix_cond;
typedef int                     ix_error;
typedef int                     ix_error_number;
typedef int                     ix_index;
typedef int			ix_mutex;
typedef int                     ix_ring;
typedef int                     ix_sds;
typedef int                     ix_share;
typedef int                     ix_trace;
typedef int                     ix_trace_token;

typedef struct ix_s_ace         ix_ace;
typedef struct ix_s_action      ix_action;
typedef struct ix_s_arena_meta  ix_arena_meta;
typedef struct ix_s_buffer_meta ix_buffer_meta;
typedef struct ix_s_cap         ix_cap;
typedef struct ix_s_dict        ix_dict;
typedef struct ix_s_dict_ent    ix_dict_ent;
typedef struct ix_s_element     ix_element, ix_search;
typedef struct ix_s_eltxxx      ix_eltxxx;
typedef struct ix_s_event       ix_event;
typedef struct ix_s_hash32      ix_hash32;
typedef struct ix_s_hash48      ix_hash48;
typedef struct ix_s_hash64      ix_hash64;
typedef struct ix_s_index_meta  ix_index_meta;
typedef struct ix_s_memory      ix_memory;
typedef struct ix_s_netif       ix_netif;
typedef struct ix_s_netif_prop  ix_netif_prop;
typedef struct ix_s_ring_meta   ix_ring_meta;
typedef struct ix_s_set         ix_set;
typedef struct ix_s_setxxx      ix_setxxx;
typedef struct ix_s_share_meta  ix_share_meta;
typedef struct ix_s_target      ix_target;
typedef struct ix_s_task        ix_task;
typedef struct ix_s_time        ix_time;
typedef struct ix_s_trace_meta  ix_trace_meta;

typedef union ix_u_arena_data   ix_arena_data;
typedef union ix_u_buffer_data  ix_buffer_data;
typedef union ix_u_index_data   ix_index_data;
typedef union ix_u_ring_data    ix_ring_data;
typedef union ix_u_share_data   ix_share_data;
typedef union ix_u_trace_data   ix_trace_data;

typedef struct ix_s_genex_pool*	ix_genex_pool;
typedef struct ix_s_genex_ts_pool* ix_genex_ts_pool;

typedef ix_error                ix_ring_func(void *context,
					     ix_ring ring, ix_share data);

typedef ix_error                ix_trace_func(void *context,
					      ix_trace trace,
					      ix_share data);

typedef ix_error                ix_set_elt_func(ix_set * set,
					ix_element * elt, void* arg_ptr);

typedef ix_error                ix_event_func(ix_event * evt);

typedef ix_error                ix_dx_msg_func(ix_sds sds, void
					       *cookie);

typedef ix_error		ix_dispatch_func(void *cookie, ix_sds sds);

typedef ix_error		ix_deferred_callback(ix_error err,
						     void *cookie,
						     ix_sds sds);

typedef ix_error		ix_oms_connect_cb(ix_error err,
						  void *ctx,
						  int connected);






 



enum ix_res_ace_message_type
{
	OMS_MSG_CREATE_ACE_REPLY = 1,	
	OMS_MSG_DELETE_ACE_REPLY,
	OMS_MSG_BIND_REPLY,
	OMS_MSG_LISTEN_REPLY,	
	OMS_MSG_UNBIND_REPLY,
	OMS_MSG_IGNORE_REPLY 
};
typedef enum ix_res_ace_message_type ix_res_ace_message_type_t; 




 






enum set_search_result
{
	NOT_RUN = 0	,
        MISS		,
        HIT
};
typedef enum set_search_result ix_set_search_result;


 
typedef enum ix_quanta_types_tag
{
    IX_TYPE_FREE         = 0x01,
    IX_TYPE_SEMAPHORE    = 0x03,
    IX_TYPE_MUTEX        = 0x05,
    IX_TYPE_CONDITION    = 0x07
} ix_quanta_types;    


 
typedef enum ix_share_types_tag
{
    IX_TYPE_SHARE        = 0x02,
    IX_TYPE_ARENA        = 0x0A,
    IX_TYPE_INDEX        = 0x0E,
    IX_TYPE_SDS          = 0x12,
    IX_TYPE_SMALL_RING   = 0x16,
    IX_TYPE_SHARE_CONTD  = 0x1A  
} ix_share_types;


typedef enum ix_buf_types_tag
{
    IX_TYPE_BUFFER       = 0xC,
    IX_TYPE_LARGE_RING   = 0x1C,
    IX_TYPE_BUFFER_CONTD = 0x2C
} ix_buf_types;    



# 623 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/constants.h" 1



 









 













 







 





 




 




 





# 624 "/opt/ixasdk/include/ix/asl.h" 2


# 1 "/opt/ixasdk/include/ix/asl/ace.h" 1



 









 













































































# 1 "/opt/ixasdk/include/ix/asl/error.h" 1



 









 




































































# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdio.h" 1 3
 

















 









 



# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 1 3






 


# 19 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 


 





 


# 61 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 





 


















 





 

 

# 131 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 


# 188 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3





 




 

# 271 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


# 283 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 

# 317 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




 





















# 33 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdio.h" 2 3





# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stdarg.h" 1 3
 
































































 






typedef void *__gnuc_va_list;



 



 

















void va_end (__gnuc_va_list);		 


 








 







 























 
 













# 175 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stdarg.h" 3


 




 

 

 

typedef __gnuc_va_list va_list;
























# 38 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdio.h" 2 3









 
typedef struct _IO_FILE FILE;








# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/libio.h" 1 3
 




























# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/_G_config.h" 1 3
 





 






# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 1 3






 


# 19 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 


 





 


# 61 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 





 


















 





 

 

# 131 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 


# 188 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3





 




 


# 269 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3











typedef unsigned int  wint_t;




 

 

# 317 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




 





















# 14 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/_G_config.h" 2 3





















typedef int _G_int16_t __attribute__ ((__mode__ (__HI__)));
typedef int _G_int32_t __attribute__ ((__mode__ (__SI__)));
typedef unsigned int _G_uint16_t __attribute__ ((__mode__ (__HI__)));
typedef unsigned int _G_uint32_t __attribute__ ((__mode__ (__SI__)));




 


















 




 














# 30 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/libio.h" 2 3
















 








# 67 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/libio.h" 3


 

















# 98 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/libio.h" 3











 
























 



















struct _IO_jump_t;  struct _IO_FILE;

 







typedef void _IO_lock_t;



 

struct _IO_marker {
  struct _IO_marker *_next;
  struct _IO_FILE *_sbuf;
   

   
  int _pos;
# 186 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/libio.h" 3

};

struct _IO_FILE {
  int _flags;		 


   
   
  char* _IO_read_ptr;	 
  char* _IO_read_end;	 
  char* _IO_read_base;	 
  char* _IO_write_base;	 
  char* _IO_write_ptr;	 
  char* _IO_write_end;	 
  char* _IO_buf_base;	 
  char* _IO_buf_end;	 
   
  char *_IO_save_base;  
  char *_IO_backup_base;   
  char *_IO_save_end;  

  struct _IO_marker *_markers;

  struct _IO_FILE *_chain;

  int _fileno;
  int _blksize;
  __off_t   _old_offset;  


   
  unsigned short _cur_column;
  signed char _vtable_offset;
  char _shortbuf[1];

   

  _IO_lock_t *_lock;








  __off64_t   _offset;
   
  int _unused2[16];

};


typedef struct _IO_FILE _IO_FILE;


struct _IO_FILE_plus;
extern struct _IO_FILE_plus _IO_2_1_stdin_;
extern struct _IO_FILE_plus _IO_2_1_stdout_;
extern struct _IO_FILE_plus _IO_2_1_stderr_;











 

 

typedef __ssize_t __io_read_fn  (void *  __cookie, char *__buf,
				       size_t __nbytes)  ;

 





typedef __ssize_t __io_write_fn  (void *  __cookie, __const char *__buf,
				      size_t __n)  ;

 





typedef int __io_seek_fn  (void *  __cookie, __off_t   __pos, int __w)  ;

 
typedef int __io_close_fn  (void *  __cookie)  ;



 
typedef __io_read_fn cookie_read_function_t;
typedef __io_write_fn cookie_write_function_t;
typedef __io_seek_fn cookie_seek_function_t;
typedef __io_close_fn cookie_close_function_t;

 
typedef struct
{
  __io_read_fn *read;		 
  __io_write_fn *write;		 
  __io_seek_fn *seek;		 
  __io_close_fn *close;		 
} _IO_cookie_io_functions_t;
typedef _IO_cookie_io_functions_t cookie_io_functions_t;

 
struct _IO_cookie_file
{
  struct _IO_FILE __file;
  const void *__vtable;
  void *__cookie;
  _IO_cookie_io_functions_t __io_functions;
};







extern int __underflow  (_IO_FILE *)    ;
extern int __uflow  (_IO_FILE *)    ;
extern int __overflow  (_IO_FILE *, int)    ;
















extern int _IO_getc  (_IO_FILE *__fp)    ;
extern int _IO_putc  (int __c, _IO_FILE *__fp)    ;
extern int _IO_feof  (_IO_FILE *__fp)    ;
extern int _IO_ferror  (_IO_FILE *__fp)    ;

extern int _IO_peekc_locked  (_IO_FILE *__fp)    ;

 



extern void _IO_flockfile  (_IO_FILE *)    ;
extern void _IO_funlockfile  (_IO_FILE *)    ;
extern int _IO_ftrylockfile  (_IO_FILE *)    ;












extern int _IO_vfscanf  (_IO_FILE * __restrict, const char * __restrict,
			     __gnuc_va_list , int *__restrict)    ;
extern int _IO_vfprintf  (_IO_FILE *__restrict, const char *__restrict,
			      __gnuc_va_list )    ;
extern __ssize_t   _IO_padn  (_IO_FILE *, int, __ssize_t  )    ;
extern size_t   _IO_sgetn  (_IO_FILE *, void *, size_t  )    ;

extern __off64_t   _IO_seekoff  (_IO_FILE *, __off64_t  , int, int)    ;
extern __off64_t   _IO_seekpos  (_IO_FILE *, __off64_t  , int)    ;

extern void _IO_free_backup_area  (_IO_FILE *)    ;






# 57 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdio.h" 2 3


 

typedef __off_t  fpos_t;




typedef __off64_t  fpos64_t;


 





 





 






 







 




 








# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/stdio_lim.h" 1 3
 




































# 110 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdio.h" 2 3



 
extern FILE *stdin;		 
extern FILE *stdout;		 
extern FILE *stderr;		 
 





 
extern int remove  (__const char *__filename)    ;
 
extern int rename  (__const char *__old, __const char *__new)    ;


 

extern FILE *tmpfile  (void)    ;








extern FILE *tmpfile64  (void)    ;

 
extern char *tmpnam  (char *__s)    ;


 

extern char *tmpnam_r  (char *__s)    ;




 






extern char *tempnam  (__const char *__dir, __const char *__pfx)    ;



 
extern int fclose  (FILE *__stream)    ;
 
extern int fflush  (FILE *__stream)    ;


 
extern int fflush_unlocked  (FILE *__stream)    ;



 
extern int fcloseall  (void)    ;




 
extern FILE *fopen  (__const char *__restrict __filename,
			 __const char *__restrict __modes)    ;
 
extern FILE *freopen  (__const char *__restrict __filename,
			   __const char *__restrict __modes,
			   FILE *__restrict __stream)    ;
# 201 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdio.h" 3


extern FILE *fopen64  (__const char *__restrict __filename,
			   __const char *__restrict __modes)    ;
extern FILE *freopen64  (__const char *__restrict __filename,
			     __const char *__restrict __modes,
			     FILE *__restrict __stream)    ;



 
extern FILE *fdopen  (int __fd, __const char *__modes)    ;



 

extern FILE *fopencookie  (void *__restrict __magic_cookie,
			       __const char *__restrict __modes,
			       _IO_cookie_io_functions_t __io_funcs)    ;

 


extern FILE *open_memstream  (char **__restrict __bufloc,
				  size_t *__restrict __sizeloc)    ;



 

extern void setbuf  (FILE *__restrict __stream, char *__restrict __buf)    ;
 


extern int setvbuf  (FILE *__restrict __stream, char *__restrict __buf,
			 int __modes, size_t __n)    ;


 

extern void setbuffer  (FILE *__restrict __stream, char *__restrict __buf,
			    size_t __size)    ;

 
extern void setlinebuf  (FILE *__stream)    ;



 
extern int fprintf  (FILE *__restrict __stream,
			 __const char *__restrict __format, ...)    ;
 
extern int printf  (__const char *__restrict __format, ...)    ;
 
extern int sprintf  (char *__restrict __s,
			 __const char *__restrict __format, ...)    ;

 
extern int vfprintf  (FILE *__restrict __s,
			  __const char *__restrict __format,
			  __gnuc_va_list  __arg)    ;
 
extern int vprintf  (__const char *__restrict __format,
			 __gnuc_va_list  __arg)    ;
 
extern int vsprintf  (char *__restrict __s,
			  __const char *__restrict __format,
			  __gnuc_va_list  __arg)    ;


 
extern int snprintf  (char *__restrict __s, size_t __maxlen,
			  __const char *__restrict __format, ...)    
     __attribute__ ((__format__ (__printf__, 3, 4)));

extern int __vsnprintf  (char *__restrict __s, size_t __maxlen,
			     __const char *__restrict __format,
			     __gnuc_va_list  __arg)    
     __attribute__ ((__format__ (__printf__, 3, 0)));
extern int vsnprintf  (char *__restrict __s, size_t __maxlen,
			   __const char *__restrict __format,
			   __gnuc_va_list  __arg)    
     __attribute__ ((__format__ (__printf__, 3, 0)));



 

extern int vasprintf  (char **__restrict __ptr,
			   __const char *__restrict __f, __gnuc_va_list  __arg)    
     __attribute__ ((__format__ (__printf__, 2, 0)));
extern int __asprintf  (char **__restrict __ptr,
			    __const char *__restrict __fmt, ...)    
     __attribute__ ((__format__ (__printf__, 2, 3)));
extern int asprintf  (char **__restrict __ptr,
			  __const char *__restrict __fmt, ...)    
     __attribute__ ((__format__ (__printf__, 2, 3)));

 
extern int vdprintf  (int __fd, __const char *__restrict __fmt,
			  __gnuc_va_list  __arg)    
     __attribute__ ((__format__ (__printf__, 2, 0)));
extern int dprintf  (int __fd, __const char *__restrict __fmt, ...)    
     __attribute__ ((__format__ (__printf__, 2, 3)));



 
extern int fscanf  (FILE *__restrict __stream,
			__const char *__restrict __format, ...)    ;
 
extern int scanf  (__const char *__restrict __format, ...)    ;
 
extern int sscanf  (__const char *__restrict __s,
			__const char *__restrict __format, ...)    ;


 
extern int vfscanf  (FILE *__restrict __s,
			 __const char *__restrict __format,
			 __gnuc_va_list  __arg)    
     __attribute__ ((__format__ (__scanf__, 2, 0)));

 
extern int vscanf  (__const char *__restrict __format, __gnuc_va_list  __arg)    
     __attribute__ ((__format__ (__scanf__, 1, 0)));

 
extern int vsscanf  (__const char *__restrict __s,
			 __const char *__restrict __format,
			 __gnuc_va_list  __arg)    
     __attribute__ ((__format__ (__scanf__, 2, 0)));



 
extern int fgetc  (FILE *__stream)    ;
extern int getc  (FILE *__stream)    ;

 
extern int getchar  (void)    ;

 




 
extern int getc_unlocked  (FILE *__stream)    ;
extern int getchar_unlocked  (void)    ;



 
extern int fgetc_unlocked  (FILE *__stream)    ;



 
extern int fputc  (int __c, FILE *__stream)    ;
extern int putc  (int __c, FILE *__stream)    ;

 
extern int putchar  (int __c)    ;

 




 
extern int fputc_unlocked  (int __c, FILE *__stream)    ;



 
extern int putc_unlocked  (int __c, FILE *__stream)    ;
extern int putchar_unlocked  (int __c)    ;




 
extern int getw  (FILE *__stream)    ;

 
extern int putw  (int __w, FILE *__stream)    ;



 
extern char *fgets  (char *__restrict __s, int __n,
			 FILE *__restrict __stream)    ;


 
extern char *fgets_unlocked  (char *__restrict __s, int __n,
				  FILE *__restrict __stream)    ;


 

extern char *gets  (char *__s)    ;



 




extern __ssize_t   __getdelim  (char **__restrict __lineptr,
				    size_t *__restrict __n, int __delimiter,
				    FILE *__restrict __stream)    ;
extern __ssize_t   getdelim  (char **__restrict __lineptr,
				  size_t *__restrict __n, int __delimiter,
				  FILE *__restrict __stream)    ;

 
extern __ssize_t   getline  (char **__restrict __lineptr,
				 size_t *__restrict __n,
				 FILE *__restrict __stream)    ;



 
extern int fputs  (__const char *__restrict __s,
		       FILE *__restrict __stream)    ;


 
extern int fputs_unlocked  (__const char *__restrict __s,
				FILE *__restrict __stream)    ;


 
extern int puts  (__const char *__s)    ;


 
extern int ungetc  (int __c, FILE *__stream)    ;


 
extern size_t fread  (void *__restrict __ptr, size_t __size,
			  size_t __n, FILE *__restrict __stream)    ;
 
extern size_t fwrite  (__const void *__restrict __ptr, size_t __size,
			   size_t __n, FILE *__restrict __s)    ;


 
extern size_t fread_unlocked  (void *__restrict __ptr, size_t __size,
				   size_t __n, FILE *__restrict __stream)    ;
extern size_t fwrite_unlocked  (__const void *__restrict __ptr,
				    size_t __size, size_t __n,
				    FILE *__restrict __stream)    ;



 
extern int fseek  (FILE *__stream, long int __off, int __whence)    ;
 
extern long int ftell  (FILE *__stream)    ;
 
extern void rewind  (FILE *__stream)    ;

 




 

















 
extern int fseeko  (FILE *__stream, __off_t __off, int __whence)    ;
 
extern __off_t ftello  (FILE *__stream)    ;


 
extern int fgetpos  (FILE *__restrict __stream,
			 fpos_t *__restrict __pos)    ;
 
extern int fsetpos  (FILE *__stream, __const fpos_t *__pos)    ;
# 523 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdio.h" 3




extern int fseeko64  (FILE *__stream, __off64_t __off, int __whence)    ;
extern __off64_t ftello64  (FILE *__stream)    ;

extern int fgetpos64  (FILE *__restrict __stream,
			   fpos64_t *__restrict __pos)    ;
extern int fsetpos64  (FILE *__stream, __const fpos64_t *__pos)    ;


 
extern void clearerr  (FILE *__stream)    ;
 
extern int feof  (FILE *__stream)    ;
 
extern int ferror  (FILE *__stream)    ;


 
extern void clearerr_unlocked  (FILE *__stream)    ;
extern int feof_unlocked  (FILE *__stream)    ;
extern int ferror_unlocked  (FILE *__stream)    ;



 
extern void perror  (__const char *__s)    ;

 


extern int sys_nerr;
extern __const char *__const sys_errlist[];


extern int _sys_nerr;
extern __const char *__const _sys_errlist[];




 
extern int fileno  (FILE *__stream)    ;



 
extern int fileno_unlocked  (FILE *__stream)    ;





 
extern FILE *popen  (__const char *__command, __const char *__modes)    ;

 
extern int pclose  (FILE *__stream)    ;




 
extern char *ctermid  (char *__s)    ;




 
extern char *cuserid  (char *__s)    ;




struct obstack;			 

 
extern int obstack_printf  (struct obstack *__restrict __obstack,
				__const char *__restrict __format, ...)    ;
extern int obstack_vprintf  (struct obstack *__restrict __obstack,
				 __const char *__restrict __format,
				 __gnuc_va_list  __args)    ;




 

 
extern void flockfile  (FILE *__stream)    ;

 

extern int ftrylockfile  (FILE *__stream)    ;

 
extern void funlockfile  (FILE *__stream)    ;










 


# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/stdio.h" 1 3
 





























 
extern __inline  int
vprintf (__const char *__restrict __fmt, __gnuc_va_list  __arg)  
{
  return vfprintf (stdout , __fmt, __arg);
}

 
extern __inline  int
getchar (void)  
{
  return _IO_getc (stdin );
}



 
extern __inline  int
getc_unlocked (FILE *__fp)  
{
  return (( __fp )->_IO_read_ptr >= ( __fp )->_IO_read_end ? __uflow ( __fp ) : *(unsigned char *) ( __fp )->_IO_read_ptr++) ;
}

 
extern __inline  int
getchar_unlocked (void)  
{
  return (( stdin  )->_IO_read_ptr >= ( stdin  )->_IO_read_end ? __uflow ( stdin  ) : *(unsigned char *) ( stdin  )->_IO_read_ptr++) ;
}



 
extern __inline  int
putchar (int __c)  
{
  return _IO_putc (__c, stdout );
}



 
extern __inline  int
fputc_unlocked (int __c, FILE *__stream)  
{
  return (((  __stream )->_IO_write_ptr >= (  __stream )->_IO_write_end) ? __overflow (  __stream , (unsigned char) ( __c )) : (unsigned char) (*(  __stream )->_IO_write_ptr++ = ( __c ))) ;
}




 
extern __inline  int
putc_unlocked (int __c, FILE *__stream)  
{
  return (((  __stream )->_IO_write_ptr >= (  __stream )->_IO_write_end) ? __overflow (  __stream , (unsigned char) ( __c )) : (unsigned char) (*(  __stream )->_IO_write_ptr++ = ( __c ))) ;
}

 
extern __inline  int
putchar_unlocked (int __c)  
{
  return (((  stdout  )->_IO_write_ptr >= (  stdout  )->_IO_write_end) ? __overflow (  stdout  , (unsigned char) ( __c )) : (unsigned char) (*(  stdout  )->_IO_write_ptr++ = ( __c ))) ;
}




 
extern __inline  __ssize_t  
getline (char **__lineptr, size_t *__n, FILE *__stream)  
{
  return __getdelim (__lineptr, __n, '\n', __stream);
}




 
extern __inline  int
feof_unlocked (FILE *__stream)  
{
  return ((( __stream )->_flags & 0x10 ) != 0) ;
}

 
extern __inline  int
ferror_unlocked (FILE *__stream)  
{
  return ((( __stream )->_flags & 0x20 ) != 0) ;
}






 

# 149 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/stdio.h" 3


# 165 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/stdio.h" 3


 

# 635 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdio.h" 2 3



 




# 83 "/opt/ixasdk/include/ix/asl/error.h" 2







 







enum ix_e_error_level {

     





    IX_ERROR_LEVEL_NONE = 0

     

















    , IX_ERROR_LEVEL_WARNING

     




















    , IX_ERROR_LEVEL_LOCAL

     













    , IX_ERROR_LEVEL_GLOBAL

     




















    , IX_ERROR_LEVEL_PANIC

     



    , IX_ERROR_LEVELS

     




    , IX_ERROR_LEVEL_ANY = -1
};

 







 




enum ix_e_error_group {

     




    IX_ERROR_GROUP_NONE = 0

     




    , IX_ERROR_GROUP_GENERIC
     
     

     


    , IX_ERROR_GROUP_OSSL

     


    , IX_ERROR_GROUP_CHANNELSERVER

     


    , IX_ERROR_GROUP_RESOLVER

     


    , IX_ERROR_GROUP_NAMESERVER

     


    , IX_ERROR_GROUP_COMMUNICATOR

     



    , IX_ERROR_GROUP_OMSUTILS

     



    , IX_ERROR_GROUP_CHNL

     




    , IX_ERROR_GROUP_APP
     
     

     



    , IX_ERROR_GROUP_ACE

     



    , IX_ERROR_GROUP_BUFFER

     



    , IX_ERROR_GROUP_CAP

     



    , IX_ERROR_GROUP_MUX

     
     

     



    , IX_ERROR_GROUP_DICT

     



    , IX_ERROR_GROUP_TIME

     



    , IX_ERROR_GROUP_EVENT

     



    , IX_ERROR_GROUP_ELEMENT

     



    , IX_ERROR_GROUP_SET
     
     

     



    , IX_ERROR_GROUP_NETIF

     



    , IX_ERROR_GROUP_MEMORY

     



    , IX_ERROR_GROUP_TRACE
     
     

     



    , IX_ERROR_GROUP_MUTEX

     



    , IX_ERROR_GROUP_COND

     



    , IX_ERROR_GROUP_SEMA
     
     

     



    , IX_ERROR_GROUP_ARENA

     



    , IX_ERROR_GROUP_RING

     



    , IX_ERROR_GROUP_SDS
     
     

     



    , IX_ERROR_GROUP_CAM

     



    , IX_ERROR_GROUP_SRAM

     



    , IX_ERROR_GROUP_DRAM

     



    , IX_ERROR_GROUP_PAD

     



    , IX_ERROR_GROUP_MAP

     



    , IX_ERROR_GROUP_SWAP

     



    , IX_ERROR_GROUP_GENEX

     



    , IX_ERROR_GROUP_XRAM

     



    , IX_ERROR_GROUP_OMSLC

     



    , IX_ERROR_GROUP_RWLOCK

     



    , IX_ERROR_GROUP_MICROACE

     


    , IX_ERROR_GROUPS
};

 




enum ix_error_generic {

     





    IX_ERROR_GENERIC_BASE = IX_ERROR_GROUP_GENERIC * 10000 

     

    , IX_ERROR_UNSPECIFIED

     






    , IX_ERROR_STOP

     



    , IX_ERROR_UNIMPL

     




    , IX_ERROR_UNINIT

     



    , IX_ERROR_NULL

     



    , IX_ERROR_RANGE

     



    , IX_ERROR_ALIGN

     



    , IX_ERROR_OOM

     




    , IX_ERROR_OOR

     





    , IX_ERROR_FINGERPRINT

     



    , IX_ERROR_INTERRUPTED

     



    , IX_ERROR_ASSERTION

     


    , IX_ERROR_GENERICS

     



    , IX_ERROR_OVERFLOW

     



    , IX_ERROR_UNDERFLOW

     




    , IX_ERROR_CODE_ANY = -1
};

 














void                    ix_error_init(int count, int length);

 




















void                    ix_error_fini(void);

 
















ix_error
ix_error_new(ix_error_level level,
	     ix_error_number code, ix_error ref, const char *fmt,
	      
	     ...)
__attribute((format(printf,( 4 ),(  5 )))) ;

 
















void
ix_error_scan(ix_error err,
	      int *stalep,
	      ix_error_level *levelp,
	      ix_error_number *codep,
	      ix_error *refp, char *buf, size_t len);

 














int
ix_error_is(ix_error err,
	    ix_error_level levl,
	    ix_error_number numb);

 








int
ix_error_is_stop(ix_error err);

 

void
ix_error_dump(FILE * fp, ix_error err);

 








ix_error
ix_sds_r_error(ix_sds sds, ix_error err);

 







ix_error
ix_sds_p_error(ix_sds sds, ix_error *errp);





 




























 









 















 




















 





 





 





 





 





 





 






 













 










# 896 "/opt/ixasdk/include/ix/asl/error.h"










 





 
















# 946 "/opt/ixasdk/include/ix/asl/error.h"









 













# 982 "/opt/ixasdk/include/ix/asl/error.h"









 












# 1017 "/opt/ixasdk/include/ix/asl/error.h"









 












# 1052 "/opt/ixasdk/include/ix/asl/error.h"










# 92 "/opt/ixasdk/include/ix/asl/ace.h" 2

# 1 "/opt/ixasdk/include/ix/asl/target.h" 1



 









 














































































# 1 "/opt/ixasdk/include/ix/asl/ring.h" 1



 









 




































































# 1 "/opt/ixasdk/include/ix/asl/arena.h" 1



 









 








































 








# 1 "/opt/ixasdk/include/ix/asl/share.h" 1



 









 
























































 













 







struct ix_s_share_meta {

     





    ix_share                link;

     





    ix_share                self;
};

 







union ix_u_share_data {
    char                    byte[512 ];
    int                     word[128 ];
};

 








ix_error                ix_share_new(ix_share *sharep);

 







ix_error                ix_share_del(ix_share share);

 








ix_error                ix_share_find_meta(ix_share share,
					   ix_share_meta **metap);

 








ix_error                ix_share_find_data(ix_share share,
					   ix_share_data **datap);






# 64 "/opt/ixasdk/include/ix/asl/arena.h" 2






 







 




enum ix_arena_error {

     





    IX_ARENA_ERROR_BASE = IX_ERROR_GROUP_ARENA * 10000 

     
	, IX_ARENA_ERROR_ACCESS

     
	, IX_ARENA_ERROR_LINK

     


    , IX_ARENA_ERRORS
};

 







struct ix_s_arena_meta {

     





    ix_share                link;

     





    ix_share                self;

     





    ix_share                last;
};

 







union ix_u_arena_data {
    char                    byte[512 ];
    int                     word[128 ];
};

 







ix_error                ix_arena_new(ix_arena *arenap);

 









ix_error                ix_arena_find_meta(ix_arena arena,
					   ix_arena_meta **metap);

 









ix_error                ix_arena_find_data(ix_arena arena,
					   ix_arena_data **datap);

 









ix_error                ix_arena_add(ix_arena arena, ix_share *newp);

 








ix_error                ix_arena_first(ix_arena arena, ix_share *sharep);

 








ix_error                ix_arena_last(ix_arena arena, ix_share *sharep);

 









ix_error                ix_arena_next(ix_arena arena, ix_share old,
				      ix_share *nextp);

 







ix_error                ix_arena_del(ix_arena arena);






# 83 "/opt/ixasdk/include/ix/asl/ring.h" 2

# 1 "/opt/ixasdk/include/ix/asl/sema.h" 1



 










# 1 "/opt/ixasdk/include/ix/asl/time.h" 1



 









 









































































# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/limits.h" 1 3



 



 



 




 





 



 












 

 




 



 








 



 













 




 








 






# 88 "/opt/ixasdk/include/ix/asl/time.h" 2









 














struct ix_s_time {

     
    long long               nsec;
};

 










 



 





 




enum ix_time_error {

     





    IX_TIME_ERROR_BASE = IX_ERROR_GROUP_TIME * 10000 

     
	, IX_TIME_ERROR_INT_OVERFLOW

     
	, IX_TIME_ERROR_INT_UNDERFLOW

     
	, IX_TIME_ERROR_OUT_OF_RANGE

     
	, IX_TIME_ERROR_TRUNCATED_TO_ZERO

     
	, IX_TIME_ERROR_DIVIDED_BY_ZERO

     
	, IX_TIME_ERROR_SYSTEM_CALL_FAILED

     
	, IX_TIME_ERROR_NORTC

     


    , IX_TIME_ERRORS
};

 











ix_error                ix_time_set(ix_time *res, int secs, int nsec);

 

















ix_error                ix_time_get(ix_time *res, int *secs, int *nsec);

 







ix_error                ix_time_huge(ix_time *res);

 







ix_error                ix_time_past(ix_time *res);

 







ix_error                ix_time_epsilon(ix_time *res);

 












ix_error                ix_time_delta(ix_time *res);

 












ix_error                ix_time_curr(ix_time *when);

 














ix_error                ix_time_real(ix_time *when);

 










ix_error                ix_time_compare(ix_time *alfa, int *lessp,
					ix_time *beta);

 










ix_error                ix_time_add(ix_time *dst, ix_time *src,
				    ix_time *delta);

 










ix_error                ix_time_sub(ix_time *dst, ix_time *src,
				    ix_time *delta);

 










ix_error                ix_time_mul(ix_time *dst, ix_time *src,
				    unsigned factor);

 











ix_error                ix_time_div(ix_time *dst, ix_time *src,
				    unsigned factor);

 










ix_error                ix_time_add_secs(ix_time *dst, ix_time *src,
					 unsigned secs);

 










ix_error                ix_time_sub_secs(ix_time *dst, ix_time *src,
					 unsigned secs);

 










ix_error                ix_time_add_nsec(ix_time *dst, ix_time *src,
					 unsigned nsec);

 










ix_error                ix_time_sub_nsec(ix_time *dst, ix_time *src,
					 unsigned nsec);






# 15 "/opt/ixasdk/include/ix/asl/sema.h" 2



 























































































 











 







 




enum ix_sema_error {

     





    IX_SEMA_ERROR_BASE = IX_ERROR_GROUP_SEMA * 10000 

     
	, IX_SEMA_ERROR_BADSTATE

     
	, IX_SEMA_ERROR_TBD

     


    , IX_SEMA_ERRORS
};

 














ix_error		ix_sema_new(ix_sema *semap, int count);

 










ix_error		ix_sema_del(ix_sema sema);

 





ix_error		ix_sema_get(ix_sema sema, int *countp);

 





ix_error		ix_sema_put(ix_sema sema, int count);

 




ix_error		ix_sema_clr(ix_sema sema);

 





ix_error		ix_sema_inc(ix_sema sema, int delta);

 










ix_error		ix_sema_dec(ix_sema sema, int delta);

 

















ix_error		ix_sema_dec_interruptible(ix_sema sema, int delta, int *intp);

 

























ix_error		ix_sema_dec_timeout(ix_sema sema, int count, int *intp, ix_time stop);

 











ix_error		ix_sema_dec_nonblocking(ix_sema sema, int delta, int *failp);

 







ix_error		ix_sema_wait(ix_sema sema);

 














ix_error		ix_sema_wait_interruptible(ix_sema sema, int *intp);

 





















ix_error		ix_sema_wait_timeout(ix_sema sema, int *intp, ix_time stop);

 










ix_error		ix_sema_wait_nonblocking(ix_sema sema, int *failp);






# 84 "/opt/ixasdk/include/ix/asl/ring.h" 2






 




enum ix_ring_error {

     





    IX_RING_ERROR_BASE = IX_ERROR_GROUP_RING * 10000 

     
	, IX_RING_ERROR_FANIN

     


    , IX_RING_ERRORS
};

 







ix_error                ix_ring_new(ix_ring *ringp);

 








ix_error                ix_ring_capacity(ix_ring ring, int *capp);

 









ix_error                ix_ring_census(ix_ring ring, int *censusp);

 





















ix_error                ix_ring_prod(ix_ring ring, ix_share data, int *fullp);

 





















ix_error                ix_ring_prod_multi(ix_ring ring, ix_share data, int *fullp);

 















ix_error                ix_ring_cons(ix_ring ring, ix_share *datap, int *emptyp);

 











ix_error                ix_ring_fanin(ix_ring ring, ix_ring fanin);

 










ix_error                ix_ring_sema(ix_ring ring, ix_sema sema);

 









ix_error                ix_ring_set_func(ix_ring ring, ix_ring_func *func, void *ctxp);

 









ix_error                ix_ring_get_func(ix_ring ring, ix_ring_func **funcp,
					 void **ctxpp);

 














ix_error                ix_ring_loop(ix_ring ring, int limit, int *countp, int *deleted);

 







ix_error                ix_ring_del(ix_ring ring);

 








ix_error                ix_ring_fini(ix_ring ring);

 











ix_error                ix_ring_drain(ix_ring ring);

 







ix_error                ix_ring_resolver(ix_ring *ringp);

 







ix_error                ix_ring_nameserver(ix_ring *ringp);

 







ix_error                ix_ring_comctlr(ix_ring *ringp);






# 93 "/opt/ixasdk/include/ix/asl/target.h" 2

# 1 "/opt/ixasdk/include/ix/asl/buffer.h" 1



 









 



































































































 




enum ix_buffer_error {

     





    IX_BUFFER_ERROR_BASE = IX_ERROR_GROUP_BUFFER * 10000 

     
    , IX_BUFFER_ERROR_UNIMP

     
    , IX_BUFFER_ERROR_OOM

     
    , IX_BUFFER_ERROR_LINK

     


    , IX_BUFFER_ERRORS
};

 
















ix_error                ix_buffer_get(ix_buffer *retp);

 









ix_error                ix_buffer_dup(ix_buffer *retp, ix_buffer old);

 









ix_error                ix_buffer_del(ix_buffer buf);

 








ix_error                ix_buffer_get_size(ix_buffer buf, size_t *retp);

 

























ix_error                ix_buffer_get_data(ix_buffer buf, int off,
					   int len, char **retp,
					   int *lenp);

 














ix_error                ix_buffer_get_pads(ix_buffer buf,
					   int *phead, int *ptail);

 












ix_error                ix_buffer_get_type(ix_buffer buf, int *ptype);





 

 

















ix_error                ix_buffer_get_ifnum(ix_buffer buf, int *pifnum);

 

















ix_error                ix_buffer_get_iftype(ix_buffer buf, int *ptype);




 

 








ix_error                ix_buffer_get_ofnum(ix_buffer buf, int *pofnum);

 

 














ix_error                ix_buffer_get_rxstat(ix_buffer buf, int *statp);









 















 









ix_error                ix_buffer_put_rxstat(ix_buffer buf, int rxstat);

 














ix_error                ix_buffer_get_rxtime(ix_buffer buf, ix_time *when);

 














ix_error                ix_buffer_get_txstat(ix_buffer buf, int *statp);



 











 














ix_error                ix_buffer_get_txtime(ix_buffer buf, ix_time *when);

 














ix_error                ix_buffer_put_data(ix_buffer buf,
					   const char *pkt, size_t len);

 















ix_error                ix_buffer_add_head(ix_buffer buf,
					   const char *hdr, size_t len);

 















ix_error                ix_buffer_add_tail(ix_buffer buf,
					   const char *tlr, size_t len);

 
















ix_error                ix_buffer_trim(ix_buffer buf, int hlen, int tlen);

 











ix_error                ix_buffer_put_type(ix_buffer buf, int ptype);

 












ix_error                ix_buffer_put_ifnum(ix_buffer buf, int ifnum);

 












ix_error                ix_buffer_put_iftype(ix_buffer buf, int iftype);

 












ix_error                ix_buffer_put_ofnum(ix_buffer buf, int ofnum);

 












ix_error                ix_buffer_put_rxtime(ix_buffer buf, const ix_time *when);

 









ix_error                ix_buffer_put_txstat(ix_buffer buf, int txstat);

 












ix_error                ix_buffer_put_txtime(ix_buffer buf, const ix_time *when);

 






































 









ix_error	ix_buffer_localize(ix_buffer old, ix_buffer *ret);

 










ix_error	ix_buffer_localize_meta(ix_buffer old, ix_buffer *ret);

 










ix_error	ix_buffer_localize_data(ix_buffer old, ix_buffer *ret);

 









ix_error	ix_buffer_globalize(ix_buffer old, ix_buffer *ret);

 










ix_error	ix_buffer_globalize_meta(ix_buffer old, ix_buffer *ret);

 










ix_error	ix_buffer_globalize_data(ix_buffer old, ix_buffer *ret);

# 840 "/opt/ixasdk/include/ix/asl/buffer.h"


# 94 "/opt/ixasdk/include/ix/asl/target.h" 2

# 1 "/opt/ixasdk/include/ix/ns.h" 1



 







 










































































 



enum ix_error_ns {
     





    IX_NS_ERROR_BASE = IX_ERROR_GROUP_NAMESERVER * 10000 ,

     


    IX_NS_ERROR_OBJECT_NOT_FOUND,

     



    IX_NS_ERROR_INVALID_OPERATION,

     


    IX_NS_ERROR_INTERNAL,

     


    IX_NS_ERROR_BAD_PARAMETER,

     



    IX_NS_ERROR_TIMEOUT,

     



    IX_NS_ERROR_BROKEN_LINK
};

 








typedef enum ix_e_ns_reply {
    IX_NS_OPEN_REPLY                = 400,
    IX_NS_CLOSE_REPLY,
    IX_NS_CREATE_DIRECTORY_REPLY,
    IX_NS_DELETE_DIRECTORY_REPLY,
    IX_NS_RESERVE_NAME_REPLY,
    IX_NS_UNRESERVE_NAME_REPLY,
    IX_NS_ADD_ACE_REPLY,
    IX_NS_REMOVE_ACE_REPLY,
    IX_NS_ADD_TASK_REPLY,
    IX_NS_REMOVE_TASK_REPLY,
    IX_NS_ADD_TARGET_REPLY,
    IX_NS_REMOVE_TARGET_REPLY,
    IX_NS_LOOKUP_REPLY,
    IX_NS_SET_PROPERTY_REPLY,
    IX_NS_GET_PROPERTY_REPLY,
    IX_NS_REMOVE_PROPERTY_REPLY,
    IX_NS_CREATE_LINK_REPLY,
    IX_NS_DELETE_LINK_REPLY,
    IX_NS_DESCRIBE_NODE_REPLY,
    IX_NS_GET_LINK_TARGET_REPLY,
    IX_NS_ENUMERATE_REPLY,
    IX_NS_FIND_WITH_PROPERTY_REPLY,
    IX_NS_CONNECT_REPLY,
    IX_NS_DISCONNECT_REPLY,
    IX_NS_REGISTER_NOTIF_REPLY,
    IX_NS_UNREGISTER_NOTIF_REPLY,
    IX_NS_COMMUNICATIONS_ERROR,
    IX_NS_TIMEOUT
} ix_ns_reply;

 



typedef enum ix_e_ns_node_type {
     




    IX_NS_NODE_ACE,

     





    IX_NS_NODE_TASK,

     




    IX_NS_NODE_TARGET,

     




    IX_NS_NODE_CROSSCALL,

     




    IX_NS_NODE_DIRECTORY,

     





    IX_NS_NODE_LINK,

     




    IX_NS_NODE_RESERVED_NAME, 
     


    IX_NS_NODE_LASTNODE
} ix_ns_node_type;

 









typedef enum ix_e_ns_notif_type {
     


    IX_NS_NOTIF_ADD,

     


    IX_NS_NOTIF_REMOVE,

     


    IX_NS_NOTIF_PROPERTY,

     



    IX_NS_NOTIF_DESTROYED,

     


    IX_NS_NOTIF_LASTNOTIF
} ix_ns_notif_type;

 








typedef struct ix_s_ns *ix_ns;

 








typedef unsigned int ix_ns_node;

 







typedef unsigned int ix_ns_notif;

 








typedef struct _ix_ns_description_t {
    char *name;
    char *path;
    ix_ns_node parent;
    ix_ns_node_type type;
} ix_ns_description_t;

 







typedef struct _ix_ns_enum_result_t {
     


    ix_ns_node node;

     


    char *path;

     


    ix_ns_node_type type;
} ix_ns_enum_result_t;

 








typedef struct _ix_ns_callback_data_t {
     




    ix_ns_reply message;

     





    ix_error    err;

     














    ix_ns_node  node;

     




    union {
         


        ix_ns_description_t     description;

         


        struct {
             



            int     exists;
            char    *property_value;
        }                       property;

         


        struct {
            ix_ring ring;
            int     comm_desc;
        }                       connect;

         



        struct {
             


            int                 count;

             


            ix_ns_enum_result_t *result_list;
        }                       enum_result;
    } message_specific;
} ix_ns_callback_data_t;

 






typedef ix_error (*IX_NS_ASYNC_CALLBACK) 
    (ix_ns ns, ix_ns_callback_data_t *datap, void *ctxp);

 




typedef struct ix_s_ns_notif_data {
    ix_ns_node          node;
    ix_ns_notif_type    change_type;
    ix_ns_notif         notif;
} ix_ns_notif_data_t;

 




typedef ix_error (*IX_NS_NOTIF_CALLBACK)
    (ix_ns ns, ix_ns_notif_data_t *datap, void *ctxp);

 
























ix_error ix_ns_open(
    ix_cap *capp, 
    IX_NS_ASYNC_CALLBACK pfn_callback, 
    void *ctxp,
    ix_ns *nsp
    );

 














ix_error ix_ns_close(
    ix_ns ns
    );

 

















ix_error ix_ns_add_task(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 

















ix_error ix_ns_remove_task(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 

















ix_error ix_ns_create_directory(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 

















ix_error ix_ns_delete_directory(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 


















ix_error ix_ns_add_target(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 

















ix_error ix_ns_remove_target(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 






















ix_error ix_ns_create_link(
    ix_ns ns, 
    ix_ns_node node, 
    const char *link_name, 
    ix_ns_node link_target
    );

 

















ix_error ix_ns_delete_link(
    ix_ns ns, 
    ix_ns_node node, 
    const char *link_name
    );

 



















ix_error ix_ns_get_link_target(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 
























ix_error ix_ns_set_property(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path,
    const char *property_name, 
    const char *property_value
    );

 
























ix_error ix_ns_get_property(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path,
    const char *property_name
    );

 





















ix_error ix_ns_remove_property(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path,
    const char *property_name
    );

 























ix_error ix_ns_lookup(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 




















ix_error ix_ns_describe_node(
    ix_ns ns, 
    ix_ns_node node
    );

 



















      
ix_error ix_ns_enumerate(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 


























      
ix_error ix_ns_find_with_property(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path,
    ix_ns_node_type type, 
    const char *property_name
    );

 


























ix_error ix_ns_register_notif(
    ix_ns ns, 
    ix_ns_node node,
    IX_NS_NOTIF_CALLBACK pfn_callback, 
    void *ctxp, 
    ix_ns_notif *notifp
    );

 

















ix_error ix_ns_unregister_notif(
    ix_ns ns, 
    ix_ns_notif notif
    );


 






typedef struct ix_s_ns_sync *ix_ns_sync;

typedef struct ix_s_ns_sync_notif *ix_ns_sync_notif;
typedef struct ix_s_ns_sync_notif_data {
    ix_ns_node          node;
    int                 change_type;
    ix_ns_sync_notif    notif;
} ix_ns_sync_notif_data_t;

typedef ix_error (*IX_NS_SYNC_NOTIF_CALLBACK)
    (ix_ns_sync nss, ix_ns_sync_notif_data_t *datap, void *ctxp);

 















ix_error ix_ns_open_sync(
    ix_cap *capp, 
    ix_ns_sync *nssp
    );

 







ix_error ix_ns_close_sync(
    ix_ns_sync nss
    );

 












ix_error ix_ns_add_task_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ns_node *taskp
    );

 










ix_error ix_ns_remove_task_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path
    );

 












ix_error ix_ns_create_directory_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ns_node *directoryp
    );

 










ix_error ix_ns_delete_directory_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path
    );

 













ix_error ix_ns_add_target_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ns_node *targetp
    );

 










ix_error ix_ns_remove_target_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path
    );

 

















ix_error ix_ns_create_link_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *link_name, 
    ix_ns_node link_target, 
    ix_ns_node *linkp
    );

 










ix_error ix_ns_delete_link_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *link_name
    );

 












ix_error ix_ns_get_link_target_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ns_node *pTarget
    );

 

















ix_error ix_ns_set_property_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    const char *property_name, 
    const char *propertyValue
    );

 






















ix_error ix_ns_get_property_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    const char *property_name, 
    int *existsp, 
    char **valuep
    );

 














ix_error ix_ns_remove_property_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    const char *property_name
    );

 
















ix_error ix_ns_lookup_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ns_node *pNode
    );

 



























ix_error ix_ns_describe_node_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    char **pName, 
    char **pPath, 
    ix_ns_node *pParent, 
    ix_ns_node_type *pType
    );

 






















      
ix_error ix_ns_enumerate_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ns_enum_result_t **resultsp, 
    int *countp
    );

 





























      
ix_error ix_ns_find_with_property_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    int type, 
    const char *property_name, 
    ix_ns_enum_result_t **resultp, 
    int *countp
    );

 



















ix_error ix_ns_register_notif_sync(
    ix_ns_sync nss, 
    ix_ns_node node,
    IX_NS_SYNC_NOTIF_CALLBACK func, 
    void *ctxp, 
    ix_ns_sync_notif *notifp
    );

 











ix_error ix_ns_unregister_notif_sync(
    ix_ns_sync nss, 
    ix_ns_sync_notif notif
    );



 



 




























ix_error ix_ns_reserve_name(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 



























ix_error ix_ns_unreserve_name(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 





























ix_error ix_ns_add_ace(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path, 
    ix_ring ring
    );

 
























ix_error ix_ns_remove_ace(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 































ix_error ix_ns_connect(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 























ix_error ix_ns_disconnect(
    ix_ns ns, 
    ix_ns_node node, 
    const char *path
    );

 
























ix_error ix_ns_reserve_name_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ns_node *reservedp
    );

 




















ix_error ix_ns_unreserve_name_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path
    );

 
























ix_error ix_ns_add_ace_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ring ring,
    ix_ns_node *acep
    );

 
























ix_error ix_ns_remove_ace_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path
    );

 


























ix_error ix_ns_connect_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path, 
    ix_ring *ringp, 
    int *comm_descp
    );

 
















ix_error ix_ns_disconnect_sync(
    ix_ns_sync nss, 
    ix_ns_node node, 
    const char *path
    );






# 95 "/opt/ixasdk/include/ix/asl/target.h" 2






 




struct ix_s_target {

     



    ix_target              *next;

     


    ix_ring                 ring;

     


    ix_ace		    *acep;

     


    char		    *name;

     


    unsigned long	    generation;
};

 















ix_error                ix_target_init(ix_target *targp,
				       ix_ace *acep, const char *name);

 








ix_error                ix_target_take(ix_target *targp, ix_buffer buf);

 









ix_error                ix_target_backlog(ix_target *targp, int *countp);

 








ix_error                ix_target_fini(ix_target *targp);

# 227 "/opt/ixasdk/include/ix/asl/target.h"



# 93 "/opt/ixasdk/include/ix/asl/ace.h" 2


# 1 "/opt/ixasdk/include/ix/asl/dict.h" 1



 









 





















 

struct ix_s_dict {
    ix_dict_ent		  * root;
};

 




enum ix_dict_error {

     





    IX_DICT_ERROR_BASE = IX_ERROR_GROUP_DICT * 10000 

     
	, IX_DICT_ERROR_DUP

     
	, IX_DICT_ERROR_NOT

     


    , IX_DICT_ERRORS
};

 

ix_error	ix_dict_new(ix_dict **dictp);

 

ix_error	ix_dict_init(ix_dict *dict);

 

ix_error	ix_dict_add_ent(ix_dict *dict, const char *name, void *here);

 

ix_error	ix_dict_get_ent(ix_dict *dict, const char *name, void **herep);

 

ix_error	ix_dict_del_ent(ix_dict *dict, const char *name);

 

ix_error	ix_dict_fini(ix_dict *dict);

 

ix_error	ix_dict_del(ix_dict *dict);






# 95 "/opt/ixasdk/include/ix/asl/ace.h" 2

# 1 "/opt/ixasdk/include/ix/asl/cap.h" 1



 









 



























































 




enum ix_cap_error {

     





    IX_CAP_ERROR_BASE = IX_ERROR_GROUP_CAP * 10000 

     
	, IX_CAP_ERROR_UNIMP

     
	, IX_CAP_ERROR_INIT

     
	, IX_CAP_ERROR_FINI

     
	, IX_CAP_ERROR_WHO

     


    , IX_CAP_ERRORS
};

 
extern int              ix_cap_evt_tune;

 
extern int              ix_cap_msg_tune;

typedef ix_error	ix_cap_f_fini(ix_cap *capp);
typedef ix_error	ix_cap_f_poll(ix_cap *capp, int *workp);
typedef ix_error	ix_cap_f_sema(ix_cap *capp, ix_sema sema, ix_time *stopp);
typedef ix_error	ix_cap_f_loop(ix_cap *capp);
typedef ix_error	ix_cap_f_down(ix_cap *capp);
typedef void		ix_mod_f_decref(void);

 




struct ix_s_cap {

     






    ix_cap_f_fini          *fini;

     




    ix_cap_f_poll          *poll;

     





    ix_cap_f_sema          *sema;

     






    ix_cap_f_loop          *loop;

     








    ix_cap_f_down	   *down;

     





    ix_mod_f_decref	   *decref;

     



    unsigned		    in_loop	:1;

     




    unsigned		    fini_pend	:1;

     


    char                   *name;

     


    ix_dict                 dict;

     









    ix_ring                 msg_ring;

     
    int                     evt_tune;

     
    int                     msg_tune;

     
    ix_sema                 con_sema;

     

     
    ix_dx_msg_func         *dxCT[128 ];

     
    void                   *dxCTCookie[128 ];

     
    ix_genex_ts_pool        gxPoolp;

     
    ix_dict                 dxGuidDict;

     
    ix_event               *event_queue;
    ix_mutex                event_mutex;

     
    int                     chnl_callback_registered;
};

 












ix_error                ix_cap_init(ix_cap *capp, const char *name);

 







ix_error                ix_cap_mt_events(ix_cap *capp);

 



ix_error		ix_cap_demux(void *ctxp, ix_ring ring, ix_share token);

 
















ix_error                ix_cap_poll(ix_cap *capp, int *workp);

 












ix_error		ix_cap_sema(ix_cap *capp, ix_sema sema, ix_time *stopp);

 











ix_error                ix_cap_loop(ix_cap *capp);

 











ix_error                ix_cap_fini(ix_cap *capp);

 









ix_error                ix_cap_fini_pending(ix_cap *capp, int *pend);

 










ix_error                ix_cap_shutdown(ix_cap *capp, int *fullp);






# 96 "/opt/ixasdk/include/ix/asl/ace.h" 2






 




enum ix_ace_error {

     





    IX_ACE_ERROR_BASE = IX_ERROR_GROUP_ACE * 10000 

     
	, IX_ACE_ERROR_UNIMP

     
	, IX_ACE_ERROR_INIT
  
     
	, IX_ACE_ERROR_FINI
  
     
	, IX_ACE_ERROR_WHO

     
	, IX_ACE_ERROR_NOTARGET

     


    , IX_ACE_ERRORS
};

 
extern int              ix_ace_msg_tune;

 
extern int              ix_ace_fin_tune;

 
extern int              ix_ace_sub_tune;

typedef ix_error	ix_ace_f_userinit(int, char **, ix_ace **);
typedef int		ix_ace_f_classify(ix_ace *, ix_ring, ix_buffer);
typedef int		ix_ace_f_classinit(ix_ace *);
typedef ix_error	ix_ace_f_shutdown(int, char **, ix_ace *);

 




struct ix_s_ace {

     




    ix_cap		   cap[1];

     




    ix_cap_f_fini	  * saved_fini;

     




    ix_cap_f_poll	  * saved_poll;

     




    ix_cap_f_sema	  * saved_sema;

     










    ix_ace_f_classify	  * classify;

     





    ix_ace_f_classinit	  * classinit;

     








    ix_ace_f_shutdown	  * shutdown;

     



    int			    argc;

     



    char		  **argv;

     

















    ix_ring                 fin_ring;

     






    ix_target               def_targ;

     
    int                     fin_tune;

     
    int                     sub_tune;
};

 

















ix_error                ix_ace_init(ix_ace *acep, const char *name);

 








ix_error		ix_ace_to_cap(ix_ace *acep, ix_cap **cappp);

 




ix_error ix_ace_get_default_target(ix_ace *acep, ix_target **targp);

 










ix_error                ix_ace_add_target(ix_ace *acep, const char *name, ix_target *targp);

 










ix_error                ix_ace_get_target(ix_ace *acep, const char *name, ix_target **targpp);

 





ix_error		ix_ace_del_target(ix_ace *acep, const char *name);

 










ix_error		ix_ace_add_set(ix_ace *acep, const char *name, ix_set *setp);

 










ix_error		ix_ace_get_set(ix_ace *acep, const char *name, ix_set **setpp);

 





ix_error		ix_ace_del_set(ix_ace *acep, const char *name);

 













ix_error               ix_ace_get_set_and_verify(ix_ace *acep, const char *name, int keys, int hint, ix_set **setpp);

 








ix_error                ix_ace_fini(ix_ace *acep);

 













ix_error                ix_ace_poll(ix_ace *acep, int *workp);

 









ix_error		ix_ace_sema(ix_ace *acep, ix_sema sema, ix_time *stopp);

 








ix_error                ix_ace_loop(ix_ace *acep);

# 498 "/opt/ixasdk/include/ix/asl/ace.h"


# 626 "/opt/ixasdk/include/ix/asl.h" 2


# 1 "/opt/ixasdk/include/ix/asl/task.h" 1



 









 















 




struct ix_s_task {

     




    ix_cap		   cap[1];

     






    ix_cap_f_fini	  * saved_fini;

     
};

 





ix_error                ix_task_init(ix_task *taskp, const char *name);

 








ix_error		ix_task_to_cap(ix_task *taskp, ix_cap **cappp);

 








ix_error                ix_task_fini(ix_task *taskp);





# 628 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/main.h" 1



 









 














 











int                     main(int argc, char **argv);






# 629 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/init.h" 1



 









 














 


















ix_error                ix_init(int argc, char **argv, ix_ace **acep);






# 630 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/demux.h" 1



 









 






 







# 1 "/opt/ixasdk/include/ix/asl/mux.h" 1



 









 






 










# 1 "/opt/ixasdk/include/ix/asl/event.h" 1



 









 




































































 




enum ix_event_error {

     





    IX_EVENT_ERROR_BASE = IX_ERROR_GROUP_EVENT * 10000 

     
	, IX_EVENT_ERROR_UNIMP

     


    , IX_EVENT_ERRORS
};

 





struct ix_s_event {
    ix_event               *prev;
    ix_event               *next;
    ix_cap		   *capp;
    ix_time                 look;
    ix_time                 when;
    ix_event_func          *func;
};

 








ix_error                ix_event_init(ix_event *event);

 








ix_error                ix_event_call(ix_event *event,
				      ix_event_func *func);

 











ix_error                ix_event_schedule(ix_cap *capp,
					  ix_event *event,
					  ix_time *when);

 








ix_error                ix_event_cancel(ix_event *event);

 










ix_error                ix_event_fini(ix_event *event);






# 32 "/opt/ixasdk/include/ix/asl/mux.h" 2







 









# 60 "/opt/ixasdk/include/ix/asl/mux.h"

extern char *ix_dxDumpSDS_new(ix_sds sds);
extern void  ix_dxDumpSDS_del(char *str);
    




struct _ix_commDesc_s {
    ix_ring        ring;
    ix_ring	   remotering;
    char	   guid[64];
    unsigned long  CD;
    unsigned long  callid;
};

typedef struct _ix_commDesc_s ix_commDesc_t;


struct _ix_oms_event_t {
    ix_event		event;
    unsigned long	callid;
    ix_cap		*capp;
};
typedef struct _ix_oms_event_t ix_oms_event_t;

struct _ix_callRecord_s {
    ix_cap			*capp;
    ix_deferred_callback 	*callback;
    void 			*cookie;
    unsigned long 		timeout;
    int				inprocess;
    ix_mutex 			mutex;
    ix_sds 			replymsg;
    ix_oms_event_t		to_event;
    ix_sds			errsds;
};

typedef struct _ix_callRecord_s ix_callRecord_t;

struct _ix_oms_callback_t {
    ix_deferred_callback *callback;
    void 		 *cookie;
};
typedef struct _ix_oms_callback_t ix_oms_callback_t;


 



enum ix_omsCallType {
    OMS_CT_ONEWAY = 1,
    OMS_CT_TWOWAY,
    OMS_CT_DEFERRED,
    OMS_CT_RETURN,
    OMS_CT_RETURN_ERROR,
    OMS_CT_MAX
};



 


typedef unsigned long    ix_timespan;


 


    
ix_error    ix_dxProcMessage(ix_cap *capp,
			     const ix_commDesc_t CD,
                             ix_sds *sds_message,
                             enum ix_omsCallType callType,
                             ix_oms_callback_t *callback,
                             ix_timespan timeout);

 


ix_error
ix_oms_formulate_reply(ix_sds sds, ix_commDesc_t *CD);








# 29 "/opt/ixasdk/include/ix/asl/demux.h" 2






 




enum ix_mux_error {

     





    IX_MUX_ERROR_BASE = IX_ERROR_GROUP_MUX * 10000 

     
    , IX_MUX_ERROR_INVALID_CAP

     
    , IX_MUX_ERROR_INVALID_ACE
    
     
    , IX_MUX_ERROR_CALLTABLE_INIT_FAILED

     
    , IX_MUX_ERROR_INVALID_OMS_MSG_TYPE
    
      
    , IX_MUX_ERROR_NULL_CALLBACK_POINTER

     
    , IX_MUX_ERROR_DEMUX_1_FAILED

     
    , IX_MUX_ERROR_HEADER_STAMP_FAILED

     
    , IX_MUX_ERROR_HEADER_PEEL_FAILED

     
    , IX_MUX_ERROR_INVALID_GENEX

     
    , IX_MUX_ERROR_INVALID_CALLTYPE

     
    , IX_MUX_ERROR_CALLS_DISABLED

     
    , IX_MUX_ERROR_CANNOT_SEND_MSG

     
    , IX_MUX_ERROR_RING_FULL_TRY_AGAIN

     
    , IX_MUX_ERROR_CANNOT_REG_DISPATCH

     
    , IX_MUX_ERROR_MALLOC_FAILED

     
    , IX_MUX_ERROR_NULL_CALLBACK

     
    , IX_MUX_ERROR_TIMEOUT

     
    , IX_OMS_ERROR_NO_CONNECT

     
    , IX_OMS_ERROR_NO_DISCONNECT

     


    , IX_MUX_ERRORS
};



 


enum ix_omsMsgType {
     
    OMS_MSG_STDOMS = 1
    
     
    ,OMS_MSG_STATUS
    
     
    ,OMS_MSG_RETURN
    
     
    ,OMS_MSG_RETURN_ERROR
    
     
    ,OMS_MSG_RESERVED_1
    ,OMS_MSG_RESERVED_2
    ,OMS_MSG_RESERVED_3
    ,OMS_MSG_RESERVED_4
    ,OMS_MSG_RESERVED_5
    
     
    ,OMS_MSG_COMCTLR_EVENT

     
    ,OMS_MSG_CHANNEL
    
     
    ,OMS_MSG_LISTEN

     
    ,OMS_MSG_BIND

     
    ,OMS_MSG_IGNORE

     
    ,OMS_MSG_UNBIND

     
    ,OMS_MSG_DELETE_ACE

     
    ,OMS_MSG_PACKET_RECIEVED

     
    ,OMS_MSG_PING_ACE

     

    ,OMS_MSG_FREE_POOL_BEGIN  
};




struct ix_dx_tmp_header_s{
    ix_ring		resring;
    ix_ring		remote_resring;
    unsigned long	CD;
    unsigned long 	callID;
    int			calltype;
    char		guid[64];
    int			errorpos;
};
typedef struct ix_dx_tmp_header_s ix_dx_tmp_header;


struct ix_dx_dispatch_entry_s{
    ix_dispatch_func 	*func;
    void 	     	*cookie;
};

typedef struct ix_dx_dispatch_entry_s ix_dx_dispatch_entry;


 

ix_error	ix_msg_demux(void *ctxp, ix_ring ring, ix_share token);

 
ix_error        ix_dx_init(ix_cap *capp);

 
ix_error        ix_dx_fini(ix_cap *capp);


 
ix_error
ix_dx_reg_msg_callback(ix_cap *capp, 
		       enum ix_omsMsgType mtype, 
		       ix_dx_msg_func *msgCB, 
		       void *cookie,
		       ix_dx_msg_func **wasCB,
    		       void **wascookie);

 
ix_error
ix_dx_reg_dispatch(ix_cap *capp,
		   const char *guid,
		   ix_dispatch_func *dispatchfunc,
		   void *cookie);

 
ix_error 	
ix_dxPeelHeader(ix_sds sds_message,
      		ix_dx_tmp_header *th);

ix_error
ix_dx_get_msg_info(ix_sds sds, int *type, int *cookie);

ix_error
ix_dx_set_remote_reply_ring(ix_sds sds_message, ix_ring rep_ring, int CD);

ix_error
ix_dx_restore_local_reply_ring(ix_sds sds, ix_ring *retring);

int ix_dx_get_sys_ringid(int omsid, int service);

ix_error ix_dx_drain_msg_ring(void *ctxp, ix_ring ring, ix_share token);






# 631 "/opt/ixasdk/include/ix/asl.h" 2


# 1 "/opt/ixasdk/include/ix/asl/fini.h" 1



 









 














 









ix_error                ix_fini(int argc, char **argv, ix_ace *acep);






# 633 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/classinit.h" 1



 









 











 






int                     ix_classify_init(ix_ace *acep);






# 634 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/classify.h" 1



 









 











 






int                     ix_classify(ix_ace *acep, ix_ring ring, ix_buffer buf);






# 635 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/action.h" 1



 









 






























































 






 






 








int                     ix_action_default(ix_ace *ace, ix_buffer buf);

 


























typedef int             ix_action_custom(ix_ace *ace, ix_buffer buf, ...);






# 636 "/opt/ixasdk/include/ix/asl.h" 2




# 1 "/opt/ixasdk/include/ix/asl/element.h" 1



 









 



























































 




enum ix_element_error {

     





    IX_ELEMENT_ERROR_BASE = IX_ERROR_GROUP_ELEMENT * 10000 

     
	, IX_ELEMENT_ERROR_NULL

     
	, IX_ELEMENT_ERROR_MEMORY

     


    , IX_ELEMENT_ERRORS
};

 





struct		 ix_s_element {
    ix_element             *prev;
    ix_element             *next;
    unsigned long          *keys;
    void		   *user_data;
};

 






ix_error                ix_element_init(ix_element *elt, int numKeys);

 








ix_error                ix_element_new(ix_element **elt, int numKeys);

 










ix_error                ix_element_set_key(ix_element *elt,
			   int which, unsigned long value);

 








ix_error
ix_element_init_keys(ix_element *elt, int numKeys, ...);

 









ix_error                ix_element_get_key(ix_element *elt,
			   int which, unsigned long *pvalue);

 












ix_error                ix_element_delete(ix_element *elt);

 













ix_error                ix_element_delete_at_location(ix_search *loc);






# 640 "/opt/ixasdk/include/ix/asl.h" 2


# 1 "/opt/ixasdk/include/ix/asl/set.h" 1



 









 














































































# 1 "/opt/ixasdk/include/ix/asl/hash.h" 1



 
















 



 

struct ix_s_hash32 {

 





    unsigned char           qm[256];

 





    ix_32bit                rm[256];

 





    ix_32bit                rt[256];
};

 







ix_error                ix_hash32_init(ix_hash32 *h);

 






ix_error                ix_hash32_set_mult(ix_hash32 *h, ix_32bit m);

 





ix_32bit                ix_hash32_inline_step(ix_hash32 *h, ix_32bit r,
					      int b);

 





ix_error                ix_hash32_run_byte(ix_hash32 *h, ix_32bit *p,
					   int b);

 




ix_error                ix_hash32_run_wide(ix_hash32 *h, ix_32bit *p,
					   ix_32bit b);

 

ix_error                ix_hash32_fini(ix_hash32 *h);

 




ix_error                ix_hash32_new(ix_hash32 **hp);

 



ix_error                ix_hash32_del(ix_hash32 *h);

 

struct ix_s_hash48 {

 





    unsigned char           qm[256];

 





    ix_48bit                rm[256];

 





    ix_48bit                rt[256];
};

 







ix_error                ix_hash48_init(ix_hash48 *h);

 






ix_error                ix_hash48_set_mult(ix_hash48 *h, ix_48bit m);

 





ix_48bit                ix_hash48_inline_step(ix_hash48 *h, ix_48bit r,
					      int b);

 





ix_error                ix_hash48_run_byte(ix_hash48 *h, ix_48bit *p,
					   int b);

 




ix_error                ix_hash48_run_wide(ix_hash48 *h, ix_48bit *p,
					   ix_48bit b);

 

ix_error                ix_hash48_fini(ix_hash48 *h);

 




ix_error                ix_hash48_new(ix_hash48 **hp);

 



ix_error                ix_hash48_del(ix_hash48 *h);

 

struct ix_s_hash64 {

 





    unsigned char           qm[256];

 





    ix_64bit                rm[256];

 





    ix_64bit                rt[256];
};

 







ix_error                ix_hash64_init(ix_hash64 *h);

 






ix_error                ix_hash64_set_mult(ix_hash64 *h, ix_64bit m);

 





ix_64bit                ix_hash64_inline_step(ix_hash64 *h, ix_64bit r,
					      int b);

 





ix_error                ix_hash64_run_byte(ix_hash64 *h, ix_64bit * p,
					   int b);

 




ix_error                ix_hash64_run_wide(ix_hash64 *h, ix_64bit * p,
					   ix_64bit b);

 

ix_error                ix_hash64_fini(ix_hash64 *h);

 




ix_error                ix_hash64_new(ix_hash64 **hp);

 



ix_error                ix_hash64_del(ix_hash64 *h);






# 93 "/opt/ixasdk/include/ix/asl/set.h" 2






 




enum ix_set_error {

     





    IX_SET_ERROR_BASE = IX_ERROR_GROUP_SET * 10000 
     
	, IX_SET_ERROR_LIMIT
     
	, IX_SET_ERROR_NULL
     
	, IX_SET_ERROR_MEMORY
     
	, IX_SET_ERROR_SEARCH_ELEMENT
     
	, IX_SET_ERROR_SEARCH_BY_KEYS
     
	, IX_SET_ERROR_DUPLICATE_ENTRY
     
	, IX_SET_ERROR_NOT_ENTRY
     
	, IX_SET_ERROR_HASH
     
	, IX_SET_ERROR_DELETE
     


    , IX_SET_ERRORS
};

struct ix_s_set {

     


    char             *setName; 

     
    int                     num_keys;

     


    int                     num_elements;

     


    ix_element             *table;
  
     

    ix_hash32	h32;

     


    int                     table_size;

     


    ix_ace*                    acePtr; 

};

 











ix_error                ix_set_new(ix_set ** set, int numKeys,
				   int sizeHint, const char *name,
				   ix_ace * acePtr);

 























ix_error                ix_set_init(ix_set * set, int numKeys,
				    int sizeHint, const char *name,
				    ix_ace * acePtr);

 


















ix_error
ix_set_search_element(ix_set * set, ix_element ** loc, int *result,
		      int *tableIndex, ix_element * searchFor);

 



















ix_error
ix_set_search_element_by_keys(ix_set * set, ix_element ** elementp,
			      int *result, int numKeys, ...);

 

























ix_error
ix_set_search_object_by_keys(ix_set * set, ix_search ** objp,
			     int numKeys, ...);

 











ix_element             *ix_set_get_element_from_search_obj(ix_search *
							   ptr);

 







ix_set_search_result ix_set_get_search_result(ix_search * ptr);

 










ix_search              *ix_set_get_search_object(ix_element * elementp,
						 ix_set_search_result
						 result);


 












ix_error                ix_set_insert_element(ix_set * set, ix_element * elt);

 













 




















ix_error
ix_set_insert_at_location(ix_set * set, ix_search * loc, ix_element * elt);

 






















ix_error                ix_set_remove_element(ix_set * set, ix_element * elt,
				      ix_search ** loc);

 













 


















ix_error ix_set_remove_at_location(ix_set * set, ix_search * loc);

 























ix_error                ix_set_foreach(ix_set * set,
				       ix_set_elt_func * callme, void* arg_ptr);

 







ix_error                ix_set_fini(ix_set * set);

 








ix_error                ix_set_delete(ix_set * set);






# 642 "/opt/ixasdk/include/ix/asl.h" 2





# 1 "/opt/ixasdk/include/ix/asl/memory.h" 1



 









 





































 




enum ix_memory_error {

     





    IX_MEMORY_ERROR_BASE = IX_ERROR_GROUP_MEMORY * 10000 

     
	, IX_MEMORY_ERROR_UNIMP

     


    , IX_MEMORY_ERRORS
};

 










ix_error                ix_memory_stats(int *usedp, int *freep);






# 647 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/netif.h" 1



 









 




























































































 














 




enum ix_netif_error {

     





    IX_NETIF_ERROR_BASE = IX_ERROR_GROUP_NETIF * 10000 

     
	, IX_NETIF_ERROR_UNIMP

     


    , IX_NETIF_ERRORS
};

 

struct ix_s_netif {

     
    void                   *___;
};

 

struct ix_s_netif_prop {

     
    void                   *___;
};

 








ix_error                ix_netif_init(ix_netif *netif, char *name);

 








ix_error                ix_netif_prop_get_count(ix_netif *netif,
						int *count);

 









ix_error                ix_netif_prop_get_by_index(ix_netif *netif,
						   int which,
						   ix_netif_prop *prop);

 









ix_error                ix_netif_prop_set_by_index(ix_netif *netif,
						   int which,
						   ix_netif_prop *prop);

 










ix_error                ix_netif_prop_get_many(ix_netif *netif,
					       int limit,
					       int *count,
					       ix_netif_prop *prop);

 








ix_error                ix_netif_prop_set_many(ix_netif *netif, int which, ix_netif_prop
					       *prop);

 









ix_error                ix_netif_fini(ix_netif *netif);

 









ix_error                ix_netif_prop_get_by_name(ix_netif *netif,
						  char *name,
						  ix_netif_prop *prop);

 









ix_error                ix_netif_prop_set_by_name(ix_netif *netif,
						  char *name,
						  ix_netif_prop *prop);






# 648 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/trace.h" 1



 









 





















































 







ix_error                ix_trace_new(ix_trace *tracep);

 










ix_error                ix_trace_census(ix_trace trace, int *census);

 







ix_error                ix_trace_prod(ix_trace trace, ix_trace_token data);

 

















ix_error                ix_trace_cons(ix_trace trace,
				      ix_trace_token *datap,
				      int *stalep, int *emptyp);

 








ix_error                ix_trace_fanin(ix_trace trace, ix_trace fanin);

 










ix_error                ix_trace_set_cons_func(ix_trace trace,
					       ix_trace_func *func,
					       void *cctx);

 







ix_error                ix_trace_poll(ix_trace trace);

 













ix_error                ix_trace_loop(ix_trace trace, int limit);

 







ix_error                ix_trace_del(ix_trace trace);






# 649 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/xcell.h" 1



 









 








 












 






 











typedef enum ix_shmem_owner_t 
{
    ix_shot_process,
    ix_shot_ring = 0x10000
} ix_shmem_owner;    

typedef enum ix_shmem_type_t
{
    ix_sht_free,
    ix_sht_semaphore,
    ix_sht_mutex,
    ix_sht_condition,
    ix_sht_share,
    ix_sht_arena,
    ix_sht_index,
    ix_sht_sds,
    ix_sht_s_ring,
    ix_sht_l_ring,
    ix_sht_buffer
} ix_shmem_type;    


typedef struct ix_share_info_t
{
    void             *p_private;
    int               smeta_handle;
    int               owner_id;
    ix_shmem_owner    owner_type;
    ix_shmem_type     mem_type;
    size_t            size;
} ix_share_info;    






# 162 "/opt/ixasdk/include/ix/asl/xcell.h"

















# 650 "/opt/ixasdk/include/ix/asl.h" 2




# 1 "/opt/ixasdk/include/ix/asl/index.h" 1



 









 












































































 












 







 







struct ix_s_index_meta {

     




    ix_arena                link;

     





    ix_share                self;

     



    ix_share                last;

     





    int                     blocks;

     





    int                     shift;
};

 











ix_error                ix_index_new(ix_index *indexp, ix_arena arena);

 












ix_error                ix_index_find_meta(ix_index handle,
					   ix_index_meta **metap);

 












ix_error                ix_index_find_data(ix_index handle,
					   ix_index_data **datap);

 












ix_error                ix_index_arena(ix_index handle, ix_arena *arenap);

 












ix_error                ix_index_count(ix_index handle, int *countp);

 














ix_error                ix_index_find(ix_index handle, int which,
				      ix_share *findp);

 







ix_error                ix_index_del(ix_index handle);






# 654 "/opt/ixasdk/include/ix/asl.h" 2


# 1 "/opt/ixasdk/include/ix/asl/sds.h" 1



 









 











































































 












 







 




enum ix_sds_error {

     





    IX_SDS_ERROR_BASE = IX_ERROR_GROUP_SDS * 10000 

     
	, IX_SDS_ERROR_ACCESS

     
	, IX_SDS_ERROR_LINK

     
	, IX_SDS_ERROR_ENCL

     
	, IX_SDS_ERROR_OFF_END

     
	, IX_SDS_ERROR_FLOAT

     


    , IX_SDS_ERRORS
};

 







ix_error                ix_sds_new(ix_sds *sdsp);

 









ix_error                ix_sds_get_position(ix_sds sds, int *offp);

 















ix_error                ix_sds_set_position(ix_sds sds, int off);

 







ix_error                ix_sds_rewind(ix_sds sds);

 







ix_error                ix_sds_del(ix_sds sds);

 












ix_error                ix_sds_attach(ix_sds sds, ix_sds enc);

 












ix_error                ix_sds_detach(ix_sds sds, ix_sds *encp);

 















ix_error		ix_sds_export(ix_sds sds, char **startp, size_t *sizep);

 













ix_error		ix_sds_import(ix_sds sds, char *start, size_t size);

 























ix_error                ix_sds_r_char(ix_sds sds, int val);



 










ix_error                ix_sds_p_char(ix_sds sds, char *valp);

 



















ix_error                ix_sds_r_octet(ix_sds sds, unsigned char val);



 










ix_error                ix_sds_p_octet(ix_sds sds, unsigned char *valp);

 


























ix_error                ix_sds_r_opaque(ix_sds sds, char *valp, size_t bytes);


 








 




















ix_error                ix_sds_p_opaque(ix_sds sds, char *valp, size_t bytes);

 








 



















ix_error                ix_sds_r_int(ix_sds sds, int val);



 










ix_error                ix_sds_p_int(ix_sds sds, int *valp);

 



















ix_error                ix_sds_r_uint(ix_sds sds, unsigned int val);


 










ix_error                ix_sds_p_uint(ix_sds sds, unsigned int *valp);

 



















ix_error                ix_sds_r_long(ix_sds sds, long val);



 










ix_error                ix_sds_p_long(ix_sds sds, long *valp);

 



















ix_error                ix_sds_r_ulong(ix_sds sds, unsigned long val);


 










ix_error                ix_sds_p_ulong(ix_sds sds, unsigned long *valp);

 



















ix_error                ix_sds_r_short(ix_sds sds, int val);



 










ix_error                ix_sds_p_short(ix_sds sds, short *valp);

 



















ix_error                ix_sds_r_ushort(ix_sds sds, unsigned val);


 










ix_error                ix_sds_p_ushort(ix_sds sds, unsigned short *valp);

 



















ix_error                ix_sds_r_longlong(ix_sds sds, long long val);



 










ix_error                ix_sds_p_longlong(ix_sds sds, long long *valp);

 



















ix_error                ix_sds_r_ulonglong(ix_sds sds, unsigned long long val);


 










ix_error                ix_sds_p_ulonglong(ix_sds sds, unsigned long long *valp);

 













ix_error                ix_sds_r_float(ix_sds sds, float val);

 














ix_error                ix_sds_p_float(ix_sds sds, float *valp);

 













ix_error                ix_sds_r_double(ix_sds sds, double val);

 














ix_error                ix_sds_p_double(ix_sds sds, double *valp);

 













ix_error                ix_sds_r_longdouble(ix_sds sds, long double val);

 














ix_error                ix_sds_p_longdouble(ix_sds sds, long double *valp);

 







ix_error                ix_sds_r_boolean(ix_sds sds, int val);

 







ix_error                ix_sds_p_boolean(ix_sds sds, int *valp);

 







ix_error                ix_sds_r_wchar(ix_sds sds, wchar_t val);

 







ix_error                ix_sds_p_wchar(ix_sds sds, wchar_t * valp);

 







ix_error                ix_sds_r_string(ix_sds sds, const char *str);

 










ix_error                ix_sds_p_string(ix_sds sds, char **strp);

 







ix_error                ix_sds_r_wstring(ix_sds sds, const wchar_t *str);

 










ix_error                ix_sds_p_wstring(ix_sds sds, wchar_t **strp);






# 656 "/opt/ixasdk/include/ix/asl.h" 2



# 1 "/opt/ixasdk/include/ix/asl/atomic.h" 1



 









 





























































 













 












ix_error                ix_atomic_init(ix_atomic *atomic);

 












ix_error                ix_atomic_inc(ix_atomic *atomic, int *get,
				      int add);

 












ix_error                ix_atomic_dec(ix_atomic *atomic, int *get,
				      int sub);

 












ix_error                ix_atomic_tas(ix_atomic *atomic, int *get,
				      int set);

 












ix_error                ix_atomic_tac(ix_atomic *atomic, int *get,
				      int clr);

 













ix_error                ix_atomic_cas(ix_atomic *atomic, int *get,
				      int cmp, int set);

 











ix_error                ix_atomic_swap(ix_atomic *atomic, int *get,
				       int set);

 









ix_error                ix_atomic_get(ix_atomic *atomic, int *get);

 









ix_error                ix_atomic_put(ix_atomic *atomic, int set);






# 659 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/cond.h" 1



 









 





















































# 1 "/opt/ixasdk/include/ix/asl/mutex.h" 1



 









 





















































 













 










 




enum ix_mutex_error {

     





    IX_MUTEX_ERROR_BASE = IX_ERROR_GROUP_MUTEX * 10000 

     
	, IX_MUTEX_ERROR_BADSTATE

     
	, IX_MUTEX_ERROR_TBD

     


    , IX_MUTEX_ERRORS
};

 








ix_error                ix_mutex_new(ix_mutex *mutex, int state);

 








ix_error		ix_mutex_lock(ix_mutex mutex);

 
























ix_error		ix_mutex_lock_interruptible(ix_mutex mutex, int *intf);

 














ix_error		ix_mutex_lock_nonblocking(ix_mutex mutex, int *busyp);

 








ix_error		ix_mutex_release(ix_mutex mutex);

 







ix_error		ix_mutex_del(ix_mutex mutex);






# 68 "/opt/ixasdk/include/ix/asl/cond.h" 2






 




enum ix_cond_error {

     





    IX_COND_ERROR_BASE = IX_ERROR_GROUP_COND * 10000 

     
	, IX_COND_ERROR_BADSTATE

     
	, IX_COND_ERROR_TBD

     


    , IX_COND_ERRORS
};

 











ix_error                ix_cond_new(ix_cond *condp);

 















ix_error		ix_cond_wait(ix_cond cond, ix_mutex mutex);

 

ix_error		ix_cond_wait_interruptible(ix_cond cond, ix_mutex mutex, int *intp);

 

























ix_error		ix_cond_signal_one(ix_cond cond);

 







ix_error		ix_cond_signal_all(ix_cond cond);

 













ix_error		ix_cond_del(ix_cond cond);






# 660 "/opt/ixasdk/include/ix/asl.h" 2



# 1 "/opt/ixasdk/include/ix/asl/spin.h" 1



 









 








































































 













 





















ix_error                ix_spin_init(ix_spin *spin);

 









ix_error                ix_spin_trylock(ix_spin *spin, int *busyp);

 








ix_error                ix_spin_lock(ix_spin *spin);

 







ix_error                ix_spin_unlock(ix_spin *spin);

 













ix_error                ix_spin_fini(ix_spin *spin);






# 663 "/opt/ixasdk/include/ix/asl.h" 2

# 1 "/opt/ixasdk/include/ix/asl/bwi.h" 1



 









 






ix_error
ix_bwi_peek(int *bwi, int *retp, int busy)
;

ix_error
ix_bwi_lock(int *bwi, int *retp, int busy)
;

ix_error
ix_bwi_done(int *bwi, int val, int busy)
;


# 664 "/opt/ixasdk/include/ix/asl.h" 2



# 16 "include/DwardMicroAce.h" 2

# 1 "/opt/ixasdk/src/microace/common/resource_manager/include/ix/microace/rm.h" 1



 







 


















 



















































# 1 "/opt/ixasdk/include/ix/res.h" 1
 







 














































 



 





 

typedef struct ix_res_t         *ix_res;         
typedef struct ix_res_sync_t    *ix_res_sync;    

 
typedef struct _ix_res_callback_data_t
{
    int msgType;
    ix_error ixTransactionError;
}ix_res_callback_data_t;

 



typedef ix_error (*ix_res_reply_callback_t)(ix_res_callback_data_t* ptrCallbackData,
                                            void* ptrContext,
                                            ix_res res);                                    
                                        
 

enum ix_resolver_error
{
    IX_RESOLVER_ERROR_BASE = IX_ERROR_GROUP_RESOLVER * 10000 ,
    
    IX_RES_INVALID_ARGUMENTS,
    IX_RES_TRANSACTION_TIMED_OUT,
    IX_RES_TARGET_ALREADY_BOUND,
    IX_RES_ACEID_DOES_NOT_EXIST,
    IX_RES_TARGETID_DOES_NOT_EXIST,
    IX_RES_BINDING_ENTRY_DOES_NOT_EXIST,
    IX_RES_UNEXPECTED_CONDITION,
    IX_RES_UNKNOWN_MESSAGE_TYPE
};

enum ix_res_internal_message_type
{
    IX_RES_OPEN_REPLY = 1,
    IX_RES_CLOSE_REPLY,
    IX_RES_CREATE_ACE,
    IX_RES_CREATE_ACE_REPLY,
    IX_RES_DELETE_ACE,
    IX_RES_DELETE_ACE_REPLY,
    IX_RES_BIND,
    IX_RES_BIND_REPLY,
    IX_RES_UNBIND,
    IX_RES_UNBIND_REPLY,
    IX_RES_TIME_OUT
};
typedef enum ix_res_internal_message_type ix_res_internal_message_type_t; 

enum ix_res_reason_type
{
    IX_RES_UNKNOWN_REASON = 0,
    IX_RES_TOO_MANY_CONNECTIONS,
    IX_RES_IS_SHUTTING_DOWN
};
typedef enum ix_res_reason_type ix_res_reason_type_t;

 





 




























ix_error ix_res_open(ix_cap* ptrCap,
                        ix_res_reply_callback_t ptrReplyCallbackFunc,
                        void* ptrContext,
                        ix_res* ptrRes);
                        
 










ix_error ix_res_close(ix_res res);

 


































ix_error ix_res_create_ace(ix_res res,
                            const char* aceName,
                            const char* psPath,
                            int location,
                            int createArgc,
                            char** createArgv);
        
 
















ix_error ix_res_delete_ace(ix_res res,
                            const char* aceName,
                            int location);
                                                                            
 
















ix_error ix_res_bind(ix_res res,
                        const char* targetName,
                        const char* aceName);

 


















ix_error ix_res_unbind(ix_res res,
                        const char* targetName,
                        const char* aceName);

 











ix_error ix_res_system_shutdown(void);

 












ix_error ix_res_open_sync(ix_cap* ptrCap, ix_res_sync* ptrResSync);

 










ix_error ix_res_close_sync(ix_res_sync resSync);

 


































ix_error ix_res_create_ace_sync(ix_res_sync resSync,
                                const char* aceName,
                                const char* psPath,
                                int location,
                                int createArgc,
                                char** createArgv);
                                
 
















ix_error ix_res_delete_ace_sync(ix_res_sync resSync,
                                const char* aceName,
                                int location);
                                                                
 
















ix_error ix_res_bind_sync(ix_res_sync resSync,
                            const char* targetName,
                            const char* aceName);

 



















ix_error ix_res_unbind_sync(ix_res_sync resSync,
                            const char* targetName,
                            const char* aceName);

 











ix_error ix_res_system_shutdown_sync(void);
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                




 
# 83 "/opt/ixasdk/src/microace/common/resource_manager/include/ix/microace/rm.h" 2







 














 






enum RmError {

     







    RM_ERROR_BASE = IX_ERROR_GROUP_MICROACE * 10000 

     

    , RM_ERROR_UNIMP
    
     
    
    , RM_ERROR_OPEN_FAILED
    
     
    
    , RM_ERROR_NOINIT

     
    
    , RM_ERROR_IOCTL_FAILED

     
    
    , RM_ERROR_OUT_OF_MEMORY

     
    
    , RM_ERROR_INVALID_MEMORY_TYPE

     
    
    , RM_ERROR_INVALID_RING_NUMBER

     
    
    , RM_ERROR_INVALID_TAG_VALUE

     
    
    , RM_ERROR_EXCEPTION_RING_EMPTY

     
    
    , RM_ERROR_LOAD_MICROCODE_FAILED

     
    
    , RM_ERROR_PATCH_SYMBOL_FAILED

     
    
    , RM_ERROR_WRITE_MICROCODE_FAILED

     
    
    , RM_ERROR_VERIFY_MICROCODE_FAILED

     
    
    , RM_ERROR_MICROENGINE_START_FAILED

     
    
    , RM_ERROR_MICROENGINE_STOP_FAILED
    
     
    
    , RM_ERROR_MICROENGINE_LOAD_NOT_DONE

     

    , RM_ERROR_RING_FULL

     
    
    , RM_ERROR_INVALID_MODE

     


     


    , RM_ERRORS

};

 


  
enum RmMemoryType
{
  RM_SRAM = 0,             
  RM_SDRAM,                
  RM_SCRATCH,              
  RM_MEMORY_INVALID
};

 


  
enum RmUcodeType
{
  RM_UCODE_SLOW_INGRESS,  
  RM_UCODE_SLOW_EGRESS,   
  RM_UCODE_FAST_INGRESS,  
  RM_UCODE_FAST_EGRESS,   
  RM_UCODE_OTHER,         
  RM_UCODE_INVALID
};


 


enum RmPortType
{
  FAST_ETHERNET = 0,
  GIGABIT_ETHERNET,
  PORTTYPE_INVALID
};

typedef enum RmMemoryType RmMemoryType;
typedef enum RmPortType   RmPortType;
typedef enum RmUcodeType  RmUcodeType;
typedef enum RmError      RmError;

 







 


  
typedef int RmTag;

 





 






typedef struct __port
{

  int        portNumber;   
  RmPortType portType;

} RmPort;


 





typedef struct __imported_symbol
{
  int   meNumber;                                 
  char  name[128 ];        
  int   value;                                    

} RmImportedSymbol;

 




typedef struct __uengConfig
{

  int rfifoSlots[16 ];     
  int rfifoSlotCount;                
  int tfifoSlots[16 ];     
  int tfifoSlotCount;                
  int portNumbers[64 ];    
  int numberOfPorts;                 
  int isLoaded:1;                    
  int isEnabled:1;                   
  int threadsActive;                 

  RmUcodeType   ucodeType;           
  void*         ucodeHandle;         
  char          ucodeName[128];      
  int           coreToMeRingNumber;    
  int           meToCoreRingNumber;    
  int           saConsumeThread;       

} RmUengConfig;

 







typedef struct _sysConfig
{

  RmPort  ports[64 ];
  int     numberOfPorts;
  int     sdramSize;
  int     sramSize;
  int     scratchSize;
  
} RmSysConfig;



 

 









ix_error                RmInit(void);

 








ix_error                RmTerm(void);


 



























ix_error                RmRegister(
				   RmTag            *rmAceTagPtr,
				   const char       *aceName,
				   ix_ace           *acePtr,
				   ix_ring_func     *func,
				   void             *ctxp,
				   int              uengMask
				  );

 









ix_error                RmUnRegister (RmTag rmAceTag);

 









ix_error                RmGetExceptionCode (
					    RmTag tag, 
					    unsigned char* code
					   );


 

















ix_error                RmSendPacket(
				     RmTag          rmAceTag,
				     ix_buffer      buffer
				     );



 








  
ix_error                RmGetSysConfig(
					RmSysConfig *sysConfig    
				      );


 













ix_error                RmSetPortConfig(int portNumbers[],int numberOfPorts);

 

 








 

 











ix_error                RmCreateMicroAce( 
					 ix_res_sync res,
					 ix_ns_sync ns,
					 const char* aceName,
					 const char* psPath,
					 int location,
					 int createArgc,
					 char** createArgv
					);

 















ix_error                RmBindMicroAce(
				       ix_res_sync res,
				       ix_ns_sync ns,
				       const char* ptrTargetName,
				       const char* ptrAceName
				      );



 



 














 


















ix_error                RmUengSetUcode(
				       int            uengNumber,
				       char*          ucodeName,
				       RmUcodeType    ucodeType,
				       unsigned int   ucodeBuffer[],
				       unsigned int   size_in_bytes
				       );

 

















ix_error                RmUengSetUofFile(
				       int            uengNumber,
				       char*          ucodeName,
				       RmUcodeType    ucodeType,
				       char*	      fileName
				       );

 













ix_error                RmUengPatchSymbols (
					    int               uengNumber,
					    RmImportedSymbol  symbols[],
					    int               numberOfSymbols
					   );

 








ix_error		RmUengLoad(
				   unsigned int     uengMask
				  );


 








ix_error		RmUengEnable(
				     unsigned int     uengMask
				    );


 







ix_error		RmUengDisable(
				      unsigned int  uengMask
				      );

 









ix_error		RmUengGetConfig(
					int          uengNumber,
					RmUengConfig *config
				       );


 









ix_error		RmUengSetConfig(
					int          uengNumber,
					RmUengConfig *config
				       );


 






















 













ix_error		RmMalloc(
				 RmMemoryType       memoryType,
				 unsigned char**    memPPtr,
				 int                sizeInBytes
				);


 







ix_error		RmFree(
			       unsigned char*      ptr
			       );

 















ix_error		RmRead(
			       RmMemoryType    memoryType,
			       unsigned int    offset,
			       unsigned int    *wordPtr,
			       unsigned int    *wordPtr2
			       );


 















ix_error		RmWrite(
			       RmMemoryType    memoryType,
			       unsigned int    offset,
			       unsigned int    firstWord,
			       unsigned int    secondWord
			       );


 





















ix_error		RmGetPhysOffset(
					RmMemoryType     memoryType,
					unsigned char*   dataPtr,
					unsigned int     *offset
					);


 











ix_error		RmGetVirtualAddress(
					    RmMemoryType     memoryType,
					    unsigned char**  pPtr,
					    unsigned int     offset
					    );

 

 








ix_error	        RmGetMemInfo(
				     int *freeSdramSize,
				     int *freeSramSize,
				     int *freeScratchSize
				     );


 

 















ix_error	        RmSetMode(int mode);


 







ix_error	        RmGetMode(int* modePtr);

 

 






typedef struct __RmUeSymInfo
{
	int meNum;
	char name[128];
	int numSymbols;
} RmUeSymInfo;

typedef struct __RmUeSym
{
	int meNum;
	RmImportedSymbol *symbols;
} RmUeSym;

ix_error 	RmUeSymInfoGet(RmUeSymInfo *);
ix_error	RmUeSymGet(RmUeSym *);
 








# 17 "include/DwardMicroAce.h" 2

# 1 "include/DwardControlBlock.h" 1
 
 
 
 
 
 





# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdint.h" 1 3
 

















 








# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 1 3






 


# 19 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 


 





 


# 61 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 





 


















 





 

 

# 131 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 

# 190 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3



 




 


# 269 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




# 283 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3


 

 

# 317 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/include/stddef.h" 3




 





















# 28 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdint.h" 2 3

# 1 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/bits/wordsize.h" 1 3
 


















# 29 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdint.h" 2 3


 

 

 
# 47 "/usr/local/armbe/lib/gcc-lib/armv4b-unknown-linux/2.95.2/../../../../armv4b-unknown-linux/include/stdint.h" 3


 
typedef unsigned char		uint8_t;
typedef unsigned short int	uint16_t;
typedef unsigned int		uint32_t;



__extension__
typedef unsigned long long int	uint64_t;



 

 
typedef signed char		int_least8_t;
typedef short int		int_least16_t;
typedef int			int_least32_t;



__extension__
typedef long long int		int_least64_t;


 
typedef unsigned char		uint_least8_t;
typedef unsigned short int	uint_least16_t;
typedef unsigned int		uint_least32_t;



__extension__
typedef unsigned long long int	uint_least64_t;



 

 
typedef signed char		int_fast8_t;





typedef int			int_fast16_t;
typedef int			int_fast32_t;
__extension__
typedef long long int		int_fast64_t;


 
typedef unsigned char		uint_fast8_t;





typedef unsigned int		uint_fast16_t;
typedef unsigned int		uint_fast32_t;
__extension__
typedef unsigned long long int	uint_fast64_t;



 








typedef int			intptr_t;


typedef unsigned int		uintptr_t;



 




__extension__
typedef long long int		intmax_t;
__extension__
typedef unsigned long long int	uintmax_t;



 











 

 




 





 






 




 





 






 









 










 











 











 

 


 



 

 








 



 






 

 




 






 



 









 









 











# 12 "include/DwardControlBlock.h" 2




 


 
 



 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 


 
 
 
 


 
 


 
 
 
 


 
 
 


 
 
 
 


 
 



 
 
 


 
 
 
 
 

 
 
 

 
 
 
 
 
 
 
 
 
 
 
 
 
 
 

 
 
 

 
 




 
 
 
 


 
 
 


 
 
 


 
 


 




 
 
 





typedef struct _flow_table_memory_area
{
  uint32_t address;
  uint32_t info;
} flowTableMemoryArea_t __attribute__((packed));

 
flowTableMemoryArea_t * flowTableMemoryArea;



 
 
 
 
 

 
 

 
 
 
 
 


 


 
 
 
 
 

 
 

 
 



typedef struct _flow_table_entries
{
   
  uint32_t received_from;            
   
  uint32_t sent_to;                  

   
  uint32_t received_bytes;           
   
  uint32_t sent_bytes;               

   

   
  uint32_t TCP_received_from;	 
  uint32_t TCP_sent_to;
  uint32_t TCP_conns;
  uint32_t doubleWord7;

  uint32_t UDP_received_from;	 
  uint32_t UDP_sent_to;
  uint32_t UDP_conns;
  uint32_t doubleWord11;

  uint32_t ICMP_received_from;	 
  uint32_t ICMP_sent_to;
  uint32_t ICMP_conns;
  uint32_t doubleWord15;

  uint32_t OTHER_received_from;	 
  uint32_t OTHER_sent_to;
  uint32_t OTHER_conns; 
  uint32_t doubleWord19;

  uint32_t doubleWord20;	 
  uint32_t doubleWord21;
  uint32_t doubleWord22;
  uint32_t doubleWord23;

   


  uint32_t timeToBeat_lo;	 
  uint32_t timeToBeat_hi;
  uint32_t rateLimit;
  uint32_t flowClassification;    
                                  

  uint32_t doubleWord28;	 
  uint32_t doubleWord29;
  uint32_t doubleWord30;
  uint32_t flowAddress;		 

} flowTableEntries_t __attribute__((packed));

 
flowTableEntries_t * flowTableEntries;




 
 
 
 
 
 
 


 
 
 
 
 
 

 
 
 

 
 
 


 
 
 
 
 





 
 
 
 
 

 


 
 
 



 
 




 
 
typedef struct _connectionEntry_t
{
   

  uint32_t state;		 

   
  uint32_t peerIP;		
  uint32_t localIP;		 
  uint16_t peerPort;		
  uint16_t localPort;

   
  uint32_t packetsSent;		 
  uint32_t packetsRecv;
  
   
  uint32_t timeStamp_hi;	 
  uint32_t timeStamp_lo;

} connectionEntry_t __attribute__((packed));

 
connectionEntry_t * connectionEntries;



 
 







 
 






 
 
 
 
 

 
 
 
 
 
 


 
 


 
 


 
 
 
 
 



 
 
 



 
 


 
 


 
 
 
 

 


 
 
 




 
 
 
 
 



 

 
 
 
 
 
 
 
 
typedef struct _scratch_memory_patched_vars
{
  uint32_t flowEntriesFreeListHead;  
  uint32_t flowEntriesNumberOfEntriesUsed;

   
  uint32_t flowCleanEntries;

  uint32_t connNumberOfEntriesUsed;  

   
  uint32_t connCleanEntries;

   
   
   
   
  uint32_t currIPLock1;		 
  uint32_t currIPLock2;

  uint32_t lock;		 

  uint32_t numEntriesLock;	 
   

  uint32_t goodPassed;		 
  uint32_t goodDropped;
  uint32_t badPassed;		 
  uint32_t badDropped;		 

  uint32_t tracked_deleted;
  uint32_t connection_misses;	 

  uint32_t fullDeletionRuns;

  uint32_t totalNumberDeletions;
} scratchStorageArea_t;

scratchStorageArea_t * scratchStorageArea;





 
 
 


 


 





 
 
 
 
 

 
 
 
 
 

 
 





 
 
 
 
 

 

 

 




 



typedef struct _stats {
    uint32_t        count;
} stats_t;

stats_t *stats;





# 18 "include/DwardMicroAce.h" 2

# 1 "include/DwardImportVars.h" 1
 
 
 
 
 
 
 

 
 
 
 
 
 
 
 
 
 
 

 
 




 

 



 
 
 

 


 
 
 


 


 


# 89 "include/DwardImportVars.h"




# 19 "include/DwardMicroAce.h" 2

 


# 36 "include/DwardMicroAce.h"


# 48 "include/DwardMicroAce.h"


# 66 "include/DwardMicroAce.h"



















 

 

typedef struct my_event         my_event;
typedef struct myAce		myAce;
struct my_event {
  ix_event base[1];
  ix_time period[1];
  myAce *acep;
};

struct myAce {

  ix_ace                          base[1];
  char                            name[128];
  unsigned int                    numberOfPackets;
  int                             outputPort;
  int                             tag;        
  int                             loopPacket:1;
  int                             sendOverTarget:1;
  int                             verbose:1;
  int                             meMask;
  char                            blockName[128];
  my_event 		          tick[1];
};


 

 

ix_error MicroAceInit(myAce *thisAce);
ix_error AllocateAce(int argc, char** argv, myAce** thisAce);
ix_error ParseOptions(int argc, char **argv, myAce* thisAce);
ix_error PrintOptions(void);
int      ExceptionHandler(void *ctxp, ix_ring ring, ix_buffer buf);
ix_error my_tick(ix_event *evp);

 


void initFlowTableEntries (void);
void initFlowTable (void);

void initConnTable (void);

 


ix_error allocAndPatch (myAce * thisAce, 
			RmMemoryType memoryType,
			char ** placeToPutIt,
			int size,
			char * variableName);

char *
intIPtoDotIP (uint32_t intIP, char * dotIP);


 



# 15 "source/init.c" 2

 

ix_error
ix_init(int argc, char **argv, ix_ace **acep)
{
  
  myAce *thisAce;

  char temp[17];

  ix_time then[1];

   

  do {	ix_error	__e;	__e = ( AllocateAce(argc, argv, &thisAce) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 30	, "AllocateAce(argc, argv, &thisAce)"	);	}	} while (0) ;

   

  do {	ix_error	__e;	__e = ( ParseOptions(argc, argv, thisAce) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 34	, "ParseOptions(argc, argv, thisAce)"	);	}	} while (0) ;

   

  do {	ix_error	__e;	__e = ( ix_ace_init(thisAce->base, thisAce->name) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 38	, "ix_ace_init(thisAce->base, thisAce->name)"	);	}	} while (0) ;
  do {	ix_error	__e;	__e = ( ix_event_init(thisAce->tick->base) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 39	, "ix_event_init(thisAce->tick->base)"	);	}	} while (0) ;

   

   

   
  do {	ix_error	__e;	__e = ( ix_time_set(thisAce->tick->period, 
		  2 , 0 ) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 47	, "ix_time_set(thisAce->tick->period, PRINT_INTERVAL_SECONDS, PRINT_INTERVAL_NANOSECONDS)"	);	}	} while (0) ;
 
  
   

  do {	ix_error	__e;	__e = ( MicroAceInit(thisAce) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 52	, "MicroAceInit(thisAce)"	);	}	} while (0) ;
   
   

  thisAce->tick->acep = thisAce;
  do {	ix_error	__e;	__e = ( ix_event_call(thisAce->tick->base, my_tick) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 57	, "ix_event_call(thisAce->tick->base, my_tick)"	);	}	} while (0) ;

   

  do {	ix_error	__e;	__e = ( ix_time_real(then) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 61	, "ix_time_real(then)"	);	}	} while (0) ;

   
   

 
  do {	ix_error	__e;	__e = ( ix_time_add_secs(then, then, 10) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 67	, "ix_time_add_secs(then, then, 10)"	);	}	} while (0) ;
  
   
  do {	ix_error	__e;	__e = ( ix_event_schedule(thisAce->base->cap, thisAce->tick->base, then) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 70	, "ix_event_schedule(thisAce->base->cap, thisAce->tick->base, then)"	);	}	} while (0) ; 


   
    *acep = thisAce->base;

  return 0;

}

ix_error ix_fini(int argc, char **argv, ix_ace *acep)
{

  myAce *thisAce;
  thisAce = (myAce *)acep;
 
   
  do {	ix_error	__e;	__e = ( RmUnRegister(thisAce->tag) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 87	, "RmUnRegister(thisAce->tag)"	);	}	} while (0) ;

 
   
  do {	ix_error	__e;	__e = ( RmTerm()  );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 91	, "RmTerm()"	);	}	} while (0) ;
   
  do {	ix_error	__e;	__e = ( ix_ace_fini(thisAce->base) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 93	, "ix_ace_fini(thisAce->base)"	);	}	} while (0) ;
  return 0;
}
 
 

ix_error AllocateAce(int argc, char** argv, myAce** thisAce)
{

  size_t                  size;

   

  size = sizeof *thisAce;

  if ((*thisAce = (myAce *) calloc(1, sizeof (myAce))) == ((void *)0) )
    return ix_error_new	( IX_ERROR_LEVEL_LOCAL ,  IX_ERROR_OOM ,  0 ,	"%s, line %d: "  "operation failed"  " in %s()"    "\n" 	"\t%s"	, "source/init.c", 109 , __FUNCTION__    	,   "Unable to allocate ace structure" 	) ;

  strcpy((*thisAce)->name,argv[1]);
  return 0;

}

 

ix_error ParseOptions(int argc, char **argv, myAce* thisAce)
{

  int  i;

  if (argc < 3)
    {
      fprintf(stderr ,"too few arguments - need meMask\n");
      return ix_error_new	( IX_ERROR_LEVEL_LOCAL , IX_ERROR_OOM ,  0 ,	"%s, line %d: "  "operation failed"  " in %s()"    "\n" 	"\t%s"	, "source/init.c", 127 , __FUNCTION__    	,   
			  "Too few arguments on command line" 	) ;
    }

   



  thisAce->meMask = atoi(argv[2]);
     

  thisAce->verbose = 0;
   
  thisAce->loopPacket = 1;
  thisAce->outputPort = 2;
  strcpy(thisAce->blockName, "COUNT");

   

  for (i = 3; i < argc; i++)
    {

      if (! __extension__	({ size_t __s1_len, __s2_len;	(__builtin_constant_p ( "-v" ) && __builtin_constant_p ( argv[i] )	&& (__s1_len = strlen ( "-v" ), __s2_len = strlen ( argv[i] ),	(! ((size_t)(const void *)((  "-v"  ) + 1) - (size_t)(const void *)(  "-v"  ) == 1)  || __s1_len >= 4)	&& (! ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1)  || __s2_len >= 4))	? memcmp ((__const char *) ( "-v" ), (__const char *) ( argv[i] ),	(__s1_len < __s2_len ? __s1_len : __s2_len) + 1)	: (__builtin_constant_p ( "-v" ) && ((size_t)(const void *)((  "-v"  ) + 1) - (size_t)(const void *)(  "-v"  ) == 1) 	&& (__s1_len = strlen ( "-v" ), __s1_len < 4)	? (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-v"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-v"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s1_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-v"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s1_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-v"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s2 =	(__const unsigned char *) (__const char *) (   argv[i]  );	register int __result =	(((__const unsigned char *) (__const char *) (  "-v"  ))[0] - __s2[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-v"  ))[1] - __s2[1]); if (  __s1_len  > 1 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-v"  ))[2] - __s2[2]);	if (  __s1_len  > 2 && __result == 0)	__result = (((__const unsigned char *)	(__const char *)  (  "-v"  ))[3]	- __s2[3]);	}	}	__result; })) )	: (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	&& (__s2_len = strlen ( argv[i] ), __s2_len < 4)	? (__builtin_constant_p ( "-v" ) && ((size_t)(const void *)((  "-v"  ) + 1) - (size_t)(const void *)(  "-v"  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-v"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s2_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-v"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-v"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-v"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s1 =	(__const unsigned char *) (__const char *) (  "-v"  );	register int __result =	__s1[0] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[0];	if (  __s2_len  > 0 && __result == 0)	{	__result = (__s1[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(__s1[2] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(__s1[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) )	: strcmp ( "-v" ,  argv[i] )))); }) )
        thisAce->verbose = 1;

      if (! __extension__	({ size_t __s1_len, __s2_len;	(__builtin_constant_p ( "-?" ) && __builtin_constant_p ( argv[i] )	&& (__s1_len = strlen ( "-?" ), __s2_len = strlen ( argv[i] ),	(! ((size_t)(const void *)((  "-?"  ) + 1) - (size_t)(const void *)(  "-?"  ) == 1)  || __s1_len >= 4)	&& (! ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1)  || __s2_len >= 4))	? memcmp ((__const char *) ( "-?" ), (__const char *) ( argv[i] ),	(__s1_len < __s2_len ? __s1_len : __s2_len) + 1)	: (__builtin_constant_p ( "-?" ) && ((size_t)(const void *)((  "-?"  ) + 1) - (size_t)(const void *)(  "-?"  ) == 1) 	&& (__s1_len = strlen ( "-?" ), __s1_len < 4)	? (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-?"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-?"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s1_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-?"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s1_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-?"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s2 =	(__const unsigned char *) (__const char *) (   argv[i]  );	register int __result =	(((__const unsigned char *) (__const char *) (  "-?"  ))[0] - __s2[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-?"  ))[1] - __s2[1]); if (  __s1_len  > 1 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-?"  ))[2] - __s2[2]);	if (  __s1_len  > 2 && __result == 0)	__result = (((__const unsigned char *)	(__const char *)  (  "-?"  ))[3]	- __s2[3]);	}	}	__result; })) )	: (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	&& (__s2_len = strlen ( argv[i] ), __s2_len < 4)	? (__builtin_constant_p ( "-?" ) && ((size_t)(const void *)((  "-?"  ) + 1) - (size_t)(const void *)(  "-?"  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-?"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s2_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-?"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-?"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-?"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s1 =	(__const unsigned char *) (__const char *) (  "-?"  );	register int __result =	__s1[0] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[0];	if (  __s2_len  > 0 && __result == 0)	{	__result = (__s1[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(__s1[2] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(__s1[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) )	: strcmp ( "-?" ,  argv[i] )))); }) )
        return PrintOptions();

      if (! __extension__	({ size_t __s1_len, __s2_len;	(__builtin_constant_p ( "-port" ) && __builtin_constant_p ( argv[i] )	&& (__s1_len = strlen ( "-port" ), __s2_len = strlen ( argv[i] ),	(! ((size_t)(const void *)((  "-port"  ) + 1) - (size_t)(const void *)(  "-port"  ) == 1)  || __s1_len >= 4)	&& (! ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1)  || __s2_len >= 4))	? memcmp ((__const char *) ( "-port" ), (__const char *) ( argv[i] ),	(__s1_len < __s2_len ? __s1_len : __s2_len) + 1)	: (__builtin_constant_p ( "-port" ) && ((size_t)(const void *)((  "-port"  ) + 1) - (size_t)(const void *)(  "-port"  ) == 1) 	&& (__s1_len = strlen ( "-port" ), __s1_len < 4)	? (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-port"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-port"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s1_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-port"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s1_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-port"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s2 =	(__const unsigned char *) (__const char *) (   argv[i]  );	register int __result =	(((__const unsigned char *) (__const char *) (  "-port"  ))[0] - __s2[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-port"  ))[1] - __s2[1]); if (  __s1_len  > 1 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-port"  ))[2] - __s2[2]);	if (  __s1_len  > 2 && __result == 0)	__result = (((__const unsigned char *)	(__const char *)  (  "-port"  ))[3]	- __s2[3]);	}	}	__result; })) )	: (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	&& (__s2_len = strlen ( argv[i] ), __s2_len < 4)	? (__builtin_constant_p ( "-port" ) && ((size_t)(const void *)((  "-port"  ) + 1) - (size_t)(const void *)(  "-port"  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-port"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s2_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-port"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-port"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-port"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s1 =	(__const unsigned char *) (__const char *) (  "-port"  );	register int __result =	__s1[0] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[0];	if (  __s2_len  > 0 && __result == 0)	{	__result = (__s1[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(__s1[2] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(__s1[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) )	: strcmp ( "-port" ,  argv[i] )))); }) )
	{
          if (++i >= argc)
            return PrintOptions();
          thisAce->outputPort = atoi(argv[i]);
          continue;
        }

      if (! __extension__	({ size_t __s1_len, __s2_len;	(__builtin_constant_p ( "-loop" ) && __builtin_constant_p ( argv[i] )	&& (__s1_len = strlen ( "-loop" ), __s2_len = strlen ( argv[i] ),	(! ((size_t)(const void *)((  "-loop"  ) + 1) - (size_t)(const void *)(  "-loop"  ) == 1)  || __s1_len >= 4)	&& (! ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1)  || __s2_len >= 4))	? memcmp ((__const char *) ( "-loop" ), (__const char *) ( argv[i] ),	(__s1_len < __s2_len ? __s1_len : __s2_len) + 1)	: (__builtin_constant_p ( "-loop" ) && ((size_t)(const void *)((  "-loop"  ) + 1) - (size_t)(const void *)(  "-loop"  ) == 1) 	&& (__s1_len = strlen ( "-loop" ), __s1_len < 4)	? (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-loop"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-loop"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s1_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-loop"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s1_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-loop"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s2 =	(__const unsigned char *) (__const char *) (   argv[i]  );	register int __result =	(((__const unsigned char *) (__const char *) (  "-loop"  ))[0] - __s2[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-loop"  ))[1] - __s2[1]); if (  __s1_len  > 1 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-loop"  ))[2] - __s2[2]);	if (  __s1_len  > 2 && __result == 0)	__result = (((__const unsigned char *)	(__const char *)  (  "-loop"  ))[3]	- __s2[3]);	}	}	__result; })) )	: (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	&& (__s2_len = strlen ( argv[i] ), __s2_len < 4)	? (__builtin_constant_p ( "-loop" ) && ((size_t)(const void *)((  "-loop"  ) + 1) - (size_t)(const void *)(  "-loop"  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-loop"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s2_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-loop"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-loop"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-loop"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s1 =	(__const unsigned char *) (__const char *) (  "-loop"  );	register int __result =	__s1[0] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[0];	if (  __s2_len  > 0 && __result == 0)	{	__result = (__s1[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(__s1[2] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(__s1[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) )	: strcmp ( "-loop" ,  argv[i] )))); }) )
        thisAce->loopPacket = 1;

      if (! __extension__	({ size_t __s1_len, __s2_len;	(__builtin_constant_p ( "-blockname" ) && __builtin_constant_p ( argv[i] )	&& (__s1_len = strlen ( "-blockname" ), __s2_len = strlen ( argv[i] ),	(! ((size_t)(const void *)((  "-blockname"  ) + 1) - (size_t)(const void *)(  "-blockname"  ) == 1)  || __s1_len >= 4)	&& (! ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1)  || __s2_len >= 4))	? memcmp ((__const char *) ( "-blockname" ), (__const char *) ( argv[i] ),	(__s1_len < __s2_len ? __s1_len : __s2_len) + 1)	: (__builtin_constant_p ( "-blockname" ) && ((size_t)(const void *)((  "-blockname"  ) + 1) - (size_t)(const void *)(  "-blockname"  ) == 1) 	&& (__s1_len = strlen ( "-blockname" ), __s1_len < 4)	? (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-blockname"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-blockname"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s1_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-blockname"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s1_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-blockname"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s2 =	(__const unsigned char *) (__const char *) (   argv[i]  );	register int __result =	(((__const unsigned char *) (__const char *) (  "-blockname"  ))[0] - __s2[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-blockname"  ))[1] - __s2[1]); if (  __s1_len  > 1 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-blockname"  ))[2] - __s2[2]);	if (  __s1_len  > 2 && __result == 0)	__result = (((__const unsigned char *)	(__const char *)  (  "-blockname"  ))[3]	- __s2[3]);	}	}	__result; })) )	: (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	&& (__s2_len = strlen ( argv[i] ), __s2_len < 4)	? (__builtin_constant_p ( "-blockname" ) && ((size_t)(const void *)((  "-blockname"  ) + 1) - (size_t)(const void *)(  "-blockname"  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-blockname"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s2_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-blockname"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-blockname"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-blockname"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s1 =	(__const unsigned char *) (__const char *) (  "-blockname"  );	register int __result =	__s1[0] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[0];	if (  __s2_len  > 0 && __result == 0)	{	__result = (__s1[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(__s1[2] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(__s1[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) )	: strcmp ( "-blockname" ,  argv[i] )))); }) )
        {
          if (++i >= argc)
            return PrintOptions();
          strcpy(thisAce->blockName, argv[i]);
          continue;
        }

      if (! __extension__	({ size_t __s1_len, __s2_len;	(__builtin_constant_p ( "-target" ) && __builtin_constant_p ( argv[i] )	&& (__s1_len = strlen ( "-target" ), __s2_len = strlen ( argv[i] ),	(! ((size_t)(const void *)((  "-target"  ) + 1) - (size_t)(const void *)(  "-target"  ) == 1)  || __s1_len >= 4)	&& (! ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1)  || __s2_len >= 4))	? memcmp ((__const char *) ( "-target" ), (__const char *) ( argv[i] ),	(__s1_len < __s2_len ? __s1_len : __s2_len) + 1)	: (__builtin_constant_p ( "-target" ) && ((size_t)(const void *)((  "-target"  ) + 1) - (size_t)(const void *)(  "-target"  ) == 1) 	&& (__s1_len = strlen ( "-target" ), __s1_len < 4)	? (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-target"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-target"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s1_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-target"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s1_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-target"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s2 =	(__const unsigned char *) (__const char *) (   argv[i]  );	register int __result =	(((__const unsigned char *) (__const char *) (  "-target"  ))[0] - __s2[0]);	if (  __s1_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-target"  ))[1] - __s2[1]); if (  __s1_len  > 1 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-target"  ))[2] - __s2[2]);	if (  __s1_len  > 2 && __result == 0)	__result = (((__const unsigned char *)	(__const char *)  (  "-target"  ))[3]	- __s2[3]);	}	}	__result; })) )	: (__builtin_constant_p ( argv[i] ) && ((size_t)(const void *)((  argv[i]  ) + 1) - (size_t)(const void *)(  argv[i]  ) == 1) 	&& (__s2_len = strlen ( argv[i] ), __s2_len < 4)	? (__builtin_constant_p ( "-target" ) && ((size_t)(const void *)((  "-target"  ) + 1) - (size_t)(const void *)(  "-target"  ) == 1) 	? (__extension__ ({ register int __result =	(((__const unsigned char *) (__const char *) (  "-target"  ))[0] - ((__const unsigned char *) (__const char *)(   argv[i]  ))[0]);	if (  __s2_len  > 0 && __result == 0)	{	__result = (((__const unsigned char *)	(__const char *) (  "-target"  ))[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(((__const unsigned char *)	(__const char *) (  "-target"  ))[2]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(((__const unsigned char *)	(__const char *) (  "-target"  ))[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) 	: (__extension__ ({ __const unsigned char *__s1 =	(__const unsigned char *) (__const char *) (  "-target"  );	register int __result =	__s1[0] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[0];	if (  __s2_len  > 0 && __result == 0)	{	__result = (__s1[1]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[1]);	if (  __s2_len  > 1 && __result == 0)	{	__result =	(__s1[2] - ((__const unsigned char *)	(__const char *) (   argv[i]  ))[2]);	if (  __s2_len  > 2 && __result == 0)	__result =	(__s1[3]	- ((__const unsigned char *)	(__const char *) (   argv[i]  ))[3]);	}	}	__result; })) )	: strcmp ( "-target" ,  argv[i] )))); }) )
        thisAce->sendOverTarget = 1;
	    }

  return 0;

}

 

ix_error PrintOptions(void)
{

  fprintf(stderr ,"Commandline Options for this ace are -- \n");
  fprintf(stderr ,"-v:\t\t\t Verbose\n");
  fprintf(stderr ,"-?:\t\t\t Print these options\n");
  fprintf(stderr ,"-port <port number>:\t\t\t output port for outgoing pkts\n");
  fprintf(stderr ,"-blockname <block name>:\t\t\t microblock name for this ace\n");
  fprintf(stderr ,"-loop:\t\t\t Loop packets back to ingress\n");
  fprintf(stderr ,"-target:\t\t\t Send packets to target\n");

  return IX_ERROR_RANGE;

}

 

ix_error MicroAceInit(myAce *thisAce)
{

  
   


   
  { if (thisAce->verbose) fprintf(stderr ,"TestMicroAce: "  "In MicroAceInit()"  ); } ;

   

  do {	ix_error	__e;	__e = ( RmInit() );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 212	, "RmInit()"	);	}	} while (0) ;

   

   

   


  do {	ix_error	__e;	__e = ( RmRegister(&thisAce->tag, thisAce->blockName, thisAce->base,                  ExceptionHandler, thisAce, thisAce->meMask) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 222	, "RmRegister(&thisAce->tag, thisAce->blockName, thisAce->base, ExceptionHandler, thisAce, thisAce->meMask)"	);	}	} while (0) ;


  { if (thisAce->verbose) fprintf(stderr ,"TestMicroAce: "  "tag allocated is %d, microblock name is %s, meMask is %x\n" ,thisAce->tag, thisAce->blockName, thisAce->meMask ); } ;


   











   


  
  if (sizeof (flowTableEntries_t) != 128 )
    {
      fprintf (stderr , "Iieeee!  flow entry defs are not the same"
	       " size!\n");
    }

   



   



  allocAndPatch (thisAce, RM_SCRATCH, (char**)&stats, 
		 16  * sizeof(stats_t),
		 "_COUNT_STATS_BLOCK" );

    





   allocAndPatch (thisAce, RM_SCRATCH, (char **)&scratchStorageArea,
		  sizeof (scratchStorageArea_t),
		  "_SCRATCH_STORAGE_AREA_LOCATION" );

   allocAndPatch(thisAce, RM_SRAM, (char**)&flowTableMemoryArea,
		 1024  * 8 ,
		 "_FLOW_TABLE_STARTING_LOCATION" );

   allocAndPatch(thisAce, RM_SDRAM, (char **)&flowTableEntries,
		 128  * 1024 ,
		 "_FLOW_TABLE_ENTRIES_LOCATION" );
    





   initFlowTableEntries ();

   initFlowTable ();

   allocAndPatch(thisAce, RM_SDRAM, (char **)&connectionEntries,
		 32  * 524288 ,
		 "_CONN_TABLE_LOCATION" );

   initConnTable ();

    


   scratchStorageArea->currIPLock1 = 0;
   scratchStorageArea->currIPLock2 = 0;
   scratchStorageArea->lock = 0;
   scratchStorageArea->numEntriesLock = 0;

    


   scratchStorageArea->goodPassed = 0;
   scratchStorageArea->goodDropped = 0;
   scratchStorageArea->badPassed = 0;
   scratchStorageArea->badDropped = 0;

   scratchStorageArea->tracked_deleted = 0;
   scratchStorageArea->connection_misses = 0;
   scratchStorageArea->fullDeletionRuns = 0;
   scratchStorageArea->totalNumberDeletions = 0;
   
   
   return 0;
}



ix_error
allocAndPatch (myAce * thisAce,
	       RmMemoryType memoryType,
	       char ** placeToPutIt,
	       int size,
	       char * variableName)
{

  uint32_t offset;
  int meNum,i, meCount=0;
  RmImportedSymbol linkerVar;
  int mask;			 



  fprintf (stderr , "Debug: name to patch is %s.\n", variableName);

   

   




  
   

 
  do {	ix_error	__e;	__e = ( RmMalloc(memoryType, (unsigned char **)placeToPutIt, size) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 349	, "RmMalloc(memoryType, (unsigned char **)placeToPutIt, size)"	);	}	} while (0) ;

  printf ("\t\t memory handle is %u.\n", *placeToPutIt);

   




  
   
   









  do {	ix_error	__e;	__e = ( RmGetPhysOffset(memoryType, 
		      (unsigned char *)*placeToPutIt,
		      &offset) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 372	, "RmGetPhysOffset(memoryType, (unsigned char *)*placeToPutIt, &offset)"	);	}	} while (0) ;
   
    





    


       
    
  
   








  mask = thisAce->meMask;

   for(meNum =0;mask;(mask) >>=1){
	if(mask & 1){
	  ++meCount;
	}
   }
   for (meNum=0; meNum <meCount; meNum++){
	linkerVar.meNumber=meNum;
	strcpy(linkerVar.name,	variableName);
	linkerVar.value=offset;
	printf("\t Patching symbol:ME %d , name = %s, value= 0x%x type = %u\n", 
	       linkerVar.meNumber, linkerVar.name, linkerVar.value, 
	       memoryType);
	do {	ix_error	__e;	__e = ( RmUengPatchSymbols(linkerVar.meNumber, &linkerVar, 1) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 409	, "RmUengPatchSymbols(linkerVar.meNumber, &linkerVar, 1)"	);	}	} while (0) ;
   }

  return 0;


}

void 
initFlowTableEntries ()
{
  int curr;

  for (curr = 0; curr < (1024  - 1); curr++)
    {
       
      flowTableEntries[curr].received_from = (unsigned) curr + (unsigned) 1;
      flowTableEntries[curr].flowAddress = 0;
    }

   
  flowTableEntries[curr].received_from = 0xffffffff ;

  scratchStorageArea->flowEntriesFreeListHead = 0;
  scratchStorageArea->flowEntriesNumberOfEntriesUsed = 0;
  scratchStorageArea->flowCleanEntries = 0;
}

void
initFlowTable (void)
{
  int curr;

  for (curr = 0; curr < 1024 ; curr++)
    {
       
      flowTableMemoryArea[curr].address = 0;
      flowTableMemoryArea[curr].info = 0;
    }
  
}

void
initConnTable (void)
{
  int curr;

  for (curr = 0; curr < 524288 ; curr++)
    {
       
       
       
       
      connectionEntries[curr].state = 0x1 ;
    }

  scratchStorageArea->connNumberOfEntriesUsed = 0;
  scratchStorageArea->connCleanEntries = 0;

}

char *
intIPtoDotIP (uint32_t intIP, char * dotIP)
{  
  char * ipCast;
  uint32_t vals[4];
  uint32_t netIntIP;
  
   
   




   
  
  vals[0] = 0xff & (intIP >> 24);
  vals[1] = 0xff & (intIP >> 16);
  vals[2] = 0xff & (intIP >> 8);
  vals[3] = 0xff & (intIP >> 0);

   





  snprintf (dotIP, 16, "%u.%u.%u.%u", vals[0], vals[1], vals[2], vals[3]);

  return (dotIP);

}


ix_error
my_tick(ix_event *bev)
{
  ix_error err;
  my_event *ev;
  myAce *acep;
  ix_time curr[1];
  ix_time then[1];
  int less, i, sum=0;

				 




  int freeList[1024 ];

  unsigned int currEntry;	 

  char ipAddress[16];		 
  char ipAddress1[16];

  ev = (my_event *)bev;
  acep = ev->acep;

   





  printf ("-----FLOWS-------------------------\n");
  printf ("DON'T TRUST ANY OF THIS!  IT IS MISLEADING!\n");

   


  for (i = 0; i < 1024 ; i++)
    {
      if (flowTableEntries[i].flowAddress != 0)
	{	  
	   
	   


	  intIPtoDotIP (flowTableEntries[i].flowAddress, ipAddress);
	   

          printf ( 
                   "%d %16s Recv pkts   Recv byts   Snt pkts "
                   "    Snt byts   (IPhdr + proto)\n", i, ipAddress);
	  printf ( "%s %12d %12d %12d %12d\n", 
		   "General:  ",
		   flowTableEntries[i].received_from,
		   flowTableEntries[i].received_bytes,
		   flowTableEntries[i].sent_to,
		   flowTableEntries[i].sent_bytes);
          printf ( 
		  "                Recv pkts   Sent pkts       Conns\n");
	  printf ( "%s %12d %12d %12d\n", 
		   "TCP:    ",
		   flowTableEntries[i].TCP_received_from,
		   flowTableEntries[i].TCP_sent_to,
		   flowTableEntries[i].TCP_conns);
	  printf ( "%s %12d %12d %12d\n", 
		   "UDP:    ",
		   flowTableEntries[i].UDP_received_from,
		   flowTableEntries[i].UDP_sent_to,
		   flowTableEntries[i].UDP_conns);
	  printf ( "%s %12d %12d %12d\n", 
		   "ICMP:   ",
		   flowTableEntries[i].ICMP_received_from,
		   flowTableEntries[i].ICMP_sent_to,
		   flowTableEntries[i].ICMP_conns);
	  printf ( "%s %12d %12d %12d\n", 
		   "OTHER:  ",
		   flowTableEntries[i].OTHER_received_from,
		   flowTableEntries[i].OTHER_sent_to,
		   flowTableEntries[i].OTHER_conns);

	  printf ( "time lo: %u time hi: %u  rateLimit: %u  class: 0x%x\n",
		   flowTableEntries[i].timeToBeat_lo,
		   flowTableEntries[i].timeToBeat_hi,
		   flowTableEntries[i].rateLimit,
		   flowTableEntries[i].flowClassification);



	}
    }

   
   
   
   
   



  printf ("-----CONNECTIONS-------------------------\n");

  for (i = 0; i < 524288 ; i++)
    {

      if ((connectionEntries[i].state != 0x0 ) &&
	  (connectionEntries[i].state != 0x1 ))
	{
	  intIPtoDotIP (connectionEntries[i].peerIP, ipAddress);
	  intIPtoDotIP (connectionEntries[i].localIP, ipAddress1);

	   
	  printf ("peerIP: %s  localIP: %s  peerPt: %hu  localPt: %hu"
		  " state: 0x%x\n",
		  ipAddress,
		  ipAddress1,
		  connectionEntries[i].peerPort,
		  connectionEntries[i].localPort,
		  connectionEntries[i].state);
	  printf ("  sent: %u   recv: %u  time_hi: %u,  time_lo: %u     "
		  "entryNum: %u\n",
		  connectionEntries[i].packetsSent,
		  connectionEntries[i].packetsRecv,
		  connectionEntries[i].timeStamp_hi,
		  connectionEntries[i].timeStamp_lo, i);

	}  
    }  



  
  for (i=0; i< 4; i++)
  {
        printf("Count for port %d = %d\n",i, stats[i].count);
 
        sum+=stats[i].count;
  }
  printf("Total count of packets=%d\n",sum);

   
  printf ("free list head is %d\n", 
	  scratchStorageArea->flowEntriesFreeListHead);
  printf ("flowEntriesNumberOfEntriesUsed is %d\n",
	  scratchStorageArea->flowEntriesNumberOfEntriesUsed);
  printf ("connNumberOfEntriesUsed is %d\n",
 	  scratchStorageArea->connNumberOfEntriesUsed);
  printf ("currIPLock1 is %u  currIPLock2 is %u\n",
	  scratchStorageArea->currIPLock1,
	  scratchStorageArea->currIPLock2
	  );
  printf ("goodPassed: %u   goodDropped: %u   "
	  "badPassed: %u   badDropped:  %u\n",
	  scratchStorageArea->goodPassed,
	  scratchStorageArea->goodDropped,
	  scratchStorageArea->badPassed,
	  scratchStorageArea->badDropped);
  printf ("tracked deleted: %u   connection lookup collisions: %u\n",
	  scratchStorageArea->tracked_deleted,
	  scratchStorageArea->connection_misses);
  printf ("full deletion rounds: %u   total conn deletions: %u\n", 
	  scratchStorageArea->fullDeletionRuns,
	  scratchStorageArea->totalNumberDeletions);

  fflush (stdout );

   
  do {	ix_error	__e;	__e = ( ix_time_add(then, &bev->when, ev->period) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 669	, "ix_time_add(then, &bev->when, ev->period)"	);	}	} while (0) ;
  then->nsec -= then->nsec % ev->period->nsec;

   

  do {	ix_error	__e;	__e = ( ix_time_curr(curr) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 674	, "ix_time_curr(curr)"	);	}	} while (0) ;
  less = 0;
  do {	ix_error	__e;	__e = ( ix_time_compare(then, &less, curr) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 676	, "ix_time_compare(then, &less, curr)"	);	}	} while (0) ;
  if(less)
    do {	ix_error	__e;	__e = ( ix_time_add(then, then, ev->period) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 678	, "ix_time_add(then, then, ev->period)"	);	}	} while (0) ;
  
  do {	ix_error	__e;	__e = ( ix_event_schedule(acep->base->cap, acep->tick->base, then) );	if (__e) {	return ix_error_new(0, 0, __e,	"failure encountered in source file %s:\n"	"%d:\t%s"	, "source/init.c"	, 680	, "ix_event_schedule(acep->base->cap, acep->tick->base, then)"	);	}	} while (0) ;
  return 0;

} 

 

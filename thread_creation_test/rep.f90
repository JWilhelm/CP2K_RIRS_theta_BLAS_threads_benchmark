program rep
  use omp_lib
  implicit none
  integer, parameter :: n = 3000, nv = 32, nrep = 400
  complex(8), allocatable :: a(:,:), b(:,:), c(:,:)
  integer :: i, mode
  real(8) :: t0
  character(len=8) :: arg
  call get_command_argument(1, arg); read (arg, *) mode
  allocate (a(n,n), b(n,nv), c(n,nv)); a = (1d-3,0d0); b = (1d0,0d0); c = 0
  call zgemm('N','N',n,nv,n,(1d0,0d0),a,n,b,n,(0d0,0d0),c,n)
  t0 = omp_get_wtime()
  if (mode == 0) then
    do i = 1, nrep
      call zgemm('N','N',n,nv,n,(1d0,0d0),a,n,b,n,(1d0,0d0),c,n)
    end do
  else
!$omp parallel if(.false.)
    do i = 1, nrep
      call zgemm('N','N',n,nv,n,(1d0,0d0),a,n,b,n,(1d0,0d0),c,n)
    end do
!$omp end parallel
  end if
  write (*,'(A,I2,A,F8.3,A,L2,I3)') 'mode', mode, ' time(s)', omp_get_wtime()-t0, ' in_parallel/level', omp_in_parallel(), omp_get_level()
end program

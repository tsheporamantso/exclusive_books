import axios from "axios";
import { useQuery } from "@tanstack/react-query";
import { Card, CardContent, CardHeader } from "@/components/ui/card"
import { Skeleton } from "@/components/ui/skeleton"

interface Book  {
  id: number,
  title: string,
  author_id: number,
  category: string,
  book_image_url: string,
  price: string,
  published_year: string,
  synopsis: string,
}

const Books = () => {
  const url = "http://localhost:3000/api/v1/books"
  
  const { data:books, isLoading, error } = useQuery({
    queryKey: [ "books" ],
    queryFn: async () => {
      const { data } = await axios.get(url)
      return data
    }
  })

  if (isLoading) {
    return (
      <Card className="w-full max-w-xs">
        <CardHeader>
          <Skeleton className="h-4 w-2/3" />
          <Skeleton className="h-4 w-1/2" />
        </CardHeader>
        <CardContent>
          <Skeleton className="aspect-video w-full" />
        </CardContent>
      </Card>
    )
  }

  if (error) {
    return <h2>{error.message}</h2>
  }

  return (
    <>
      <h2 className="text-3xl font-bold text-center mt-3 capitalize">book list</h2>

      {books.map((book:Book) => {
        return (
          <Card className="w-full max-w-xs">
            <div key={book.id}>
              <div className="flex flex-col-reverse items-start gap-2">
                <img className="w-[150px] rounded-lg shadow-lg" src={`http://localhost:3000${book.book_image_url}`} alt={book.title} />
                <h2 className="text-2xl">{book.title}</h2>
              </div> 
            </div>
          </Card>  
        )
      })}
    </>
  )
}

export default Books;

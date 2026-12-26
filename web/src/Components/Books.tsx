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
  author: {
    id: number,
    first_name: string,
    last_name: string
  }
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
      <>
        <Skeleton className="w-[150px] h-4 text-center mt-3 mb-12"/>
        <div className="grid sm:grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 ">
          <Card className="w-full max-w-xs">
            <CardContent>
              <div className="flex flex-col items-center gap-4">
                <Skeleton className="w-[200px] h-4"/>
              </div> 
            </CardContent>
          </Card>
        </div>
      </>
    )
  }

  if (error) {
    return <h2>{error.message}</h2>
  }

  return (
    <>
      <h2 className="text-3xl font-bold text-center mt-3 mb-12 capitalize">book list</h2>

      <div className="grid sm:grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6">
        {books.map((book:Book) => {
          return (
            <Card key={book.id} className="w-full max-w-xs">
              <CardContent>
                <div className="flex flex-col items-center gap-4">
                  <img className="w-[150px] rounded-lg shadow-lg" src={`http://localhost:3000${book.book_image_url}`} alt={book.title} />
                  <h2 className="text-lg">{book.title}</h2>
                  <p className="text-lg font-bold">{book.author.first_name} {book.author.last_name}</p>
                  <span className="font-bold text-2xl">R {book.price}</span>
                </div>
                </CardContent>
            </Card>
          )
        })}
      </div>
    </>
  )
}

export default Books;

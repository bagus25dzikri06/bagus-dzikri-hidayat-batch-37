export const countDays = (startDate, endDate) => {
    const start = new Date(startDate);
    const end = new Date(endDate);

    return (Math.floor(end - start) / (1000 * 60 * 60 * 24)) + 1;
};
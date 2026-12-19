export const countDays = (startDate, endDate) => {
    const start = new Date(startDate);
    const end = new Date(endDate);

    // Strip time and local timezone offsets by converting to UTC midnight
    const utcStart = Date.UTC(start.getFullYear(), start.getMonth(), start.getDate());
    const utcEnd = Date.UTC(end.getFullYear(), end.getMonth(), end.getDate());

    return Math.round((utcEnd - utcStart) / (1000 * 60 * 60 * 24));
};